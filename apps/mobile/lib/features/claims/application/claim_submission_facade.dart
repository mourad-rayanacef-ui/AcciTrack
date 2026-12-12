import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/outbox/commands/submit_claim_command.dart';
import 'package:mobile/core/outbox/commands/upload_evidence_command.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_providers.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/uuid.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/domain/form_engine/condition_evaluator.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/validators/claim_form_validator.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

final class SubmissionLaunchResult {
  const SubmissionLaunchResult({
    required this.draftId,
    required this.clientRequestId,
    this.claimNumber,
    this.serverClaimId,
    this.isQueuedOffline = false,
    this.isSent = false,
  });

  final String draftId;
  final String clientRequestId;
  final String? claimNumber;
  final String? serverClaimId;
  final bool isQueuedOffline;
  final bool isSent;
}

final class ClaimSubmissionFacade {
  ClaimSubmissionFacade(this._ref);

  final Ref _ref;

  Future<Result<SubmissionLaunchResult>> enqueueAndSubmit({
    required ClaimDraft draft,
    required Map<String, dynamic>? schema,
    Set<String>? validWilayaCodes,
    bool awaitDrain = false,
  }) async {
    final env = _ref.read(appEnvProvider);
    final clock = _ref.read(clockProvider);
    final now = clock.now();

    if (env.isProto) {
      return _submitProtoFake(draft: draft, now: now);
    }

    if (schema != null) {
      final allErrors = ClaimFormValidator.validateAllSteps(
        schema,
        draft,
        validWilayaCodes: validWilayaCodes,
        now: now,
      );
      if (allErrors.isNotEmpty) {
        final firstBadStep = allErrors.keys.reduce((a, b) => a < b ? a : b);
        final firstErrors = allErrors[firstBadStep] ?? const <String, String>{};
        return Err<SubmissionLaunchResult>(
          ValidationFailure(
            <String, String>{
              ...firstErrors,
              '_step': '$firstBadStep',
            },
          ),
        );
      }
    }

    final clientRequestId = _ensureUuid(draft.clientRequestId);
    final frozenAnswers = Map<String, dynamic>.from(draft.answers);
    frozenAnswers['declaration_accepted'] = draft.declarationAccepted;
    if (draft.signatureData != null) {
      frozenAnswers['signature'] = draft.signatureData;
    } else if (draft.signatureStrokes.isNotEmpty) {
      frozenAnswers['signature'] = draft.signatureStrokes;
    }

    final parsedSchema =
        schema != null ? ClaimFormSchema.fromJson(schema) : null;
    final pruned = parsedSchema != null
        ? ConditionEvaluator.pruneHidden(
            schema: parsedSchema,
            answers: frozenAnswers,
            groups: draft.groups,
            evidenceSlots: draft.evidenceSlots,
          )
        : PrunedFormPayload(
            answers: frozenAnswers,
            groups: draft.groups,
            evidenceSlots: draft.evidenceSlots,
          );

    final frozenDraft = draft.clone().copyWith(
          status: 'queued',
          currentStep: 11,
          clientRequestId: clientRequestId,
          answers: frozenAnswers,
          updatedAt: now,
        );

    final draftRepo = _ref.read(claimDraftRepositoryProvider);
    final savedRes = await draftRepo.saveDraft(frozenDraft);
    if (savedRes.isErr) {
      return Err<SubmissionLaunchResult>(savedRes.failureOrNull!);
    }

    final outboxRepo = _ref.read(outboxRepositoryProvider);
    final existingCmds = await outboxRepo.getAllCommands();
    final submitIdempotencyKey = clientRequestId;
    final alreadyEnqueued = existingCmds.any(
      (c) =>
          c.type == OutboxCommand.typeSubmitClaim &&
          c.idempotencyKey == submitIdempotencyKey &&
          c.state != 'failed',
    );

    if (!alreadyEnqueued) {
      final storageItemsRes =
          await _ref.read(storageRepositoryProvider).getEvidenceItems();
      final storageItems =
          storageItemsRes.valueOrNull ?? const <EvidenceItem>[];
      final itemsById = <String, EvidenceItem>{
        for (final item in storageItems) item.id: item,
      };

      final uid = frozenDraft.driverUid;
      final uploadRequests = <OutboxEnqueueRequest>[];
      final uploadIds = <String>[];
      final evidencePayloads = <Map<String, dynamic>>[];
      final seenEvidenceIds = <String>{};

      for (final slotEntry in pruned.evidenceSlots.entries) {
        final slotKey = slotEntry.key;
        for (final evId in slotEntry.value) {
          if (!seenEvidenceIds.add(evId)) continue;

          final cmdId = 'up_${frozenDraft.id}_$evId';
          uploadIds.add(cmdId);
          uploadRequests.add(
            OutboxEnqueueRequest(
              command: UploadEvidenceCommand(
                id: cmdId,
                idempotencyKey: 'up_${clientRequestId}_$evId',
                attempts: 0,
                createdAt: now,
                evidenceId: evId,
                uid: uid,
                claimDraftId: frozenDraft.id,
              ),
            ),
          );

          final item = itemsById[evId];
          final rawType = item?.type.value ?? 'scene';
          final serverType = rawType == 'other' ? 'document' : rawType;
          evidencePayloads.add({
            'evidenceId': evId,
            'slotKey': slotKey,
            'type': serverType,
            'stagingPath': 'staging/$uid/$evId.webp',
            'thumbStagingPath': 'staging/$uid/${evId}_thumb.webp',
            'sha256': item?.sha256Webp ?? ('0' * 64),
            'originalSha256': item?.sha256Original ?? ('0' * 64),
            'width': (item?.width ?? 1280).clamp(320, 4096),
            'height': (item?.height ?? 720).clamp(320, 4096),
            'sizeBytes': (item?.sizeBytes ?? 1024).clamp(1, 2000000),
            'capturedAt':
                (item?.capturedAt ?? now).toUtc().toIso8601String(),
            'gps': (item?.lat != null && item?.lng != null)
                ? {
                    'lat': item!.lat!,
                    'lng': item.lng!,
                    'accuracyM': (item.accuracyM ?? 50.0).clamp(0.0, 5000.0),
                  }
                : null,
          });
        }
      }

      final submitRequest = OutboxEnqueueRequest(
        command: SubmitClaimCommand(
          id: 'sub_${frozenDraft.id}',
          idempotencyKey: submitIdempotencyKey,
          attempts: 0,
          createdAt: now,
          claimDraftId: frozenDraft.id,
          payload: <String, dynamic>{
            'draftId': frozenDraft.id,
            'clientRequestId': submitIdempotencyKey,
            'schemaId': frozenDraft.schemaId,
            'schemaVersion': frozenDraft.schemaVersion,
            'vehicleId': frozenDraft.vehicleId ??
                pruned.answers['vehicle']?.toString() ??
                '',
            'answers': pruned.answers,
            'groups': pruned.groups,
            'evidence': evidencePayloads,
            'declaration': {
              'acceptedAt': now.toUtc().toIso8601String(),
              'textVersion': 'v1',
            },
          },
        ),
        dependsOnIds: uploadIds,
      );

      await outboxRepo.enqueue([...uploadRequests, submitRequest]);
    }

    try {
      await _ref
          .read(deadlineNotificationServiceProvider)
          .cancelForTarget('draft:${frozenDraft.id}');
    } catch (_) {}

    final scheduler = _ref.read(outboxSchedulerProvider);
    final wifiOnly = _ref.read(outboxWifiOnlyProvider);
    await scheduler.scheduleDrain(requireUnmetered: wifiOnly);

    final worker = _ref.read(outboxWorkerProvider);
    if (awaitDrain) {
      final report = await worker.drain();
      final receipt = _ref.read(submissionReceiptsProvider)[frozenDraft.id];
      return Ok(
        SubmissionLaunchResult(
          draftId: frozenDraft.id,
          clientRequestId: submitIdempotencyKey,
          claimNumber: receipt?.claimNumber,
          serverClaimId: receipt?.claimId,
          isQueuedOffline: report.skippedOffline || report.skippedWifiOnly,
          isSent: receipt != null,
        ),
      );
    }

    unawaited(worker.drain());
    return Ok(
      SubmissionLaunchResult(
        draftId: frozenDraft.id,
        clientRequestId: submitIdempotencyKey,
      ),
    );
  }

  Future<void> retrySubmission(String draftId) async {
    final clock = _ref.read(clockProvider);
    final outboxRepo = _ref.read(outboxRepositoryProvider);
    await outboxRepo.retryDraftCommands(draftId, now: clock.now());

    final scheduler = _ref.read(outboxSchedulerProvider);
    await scheduler.scheduleDrain(
      requireUnmetered: _ref.read(outboxWifiOnlyProvider),
    );
    await _ref.read(outboxWorkerProvider).drain();
  }

  Future<Result<SubmissionLaunchResult>> _submitProtoFake({
    required ClaimDraft draft,
    required DateTime now,
  }) async {
    final numSuffix =
        (now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    final claimNumber = 'AT-${now.year}-$numSuffix';
    final claimId = 'clm_${now.millisecondsSinceEpoch}';
    final claim = ClaimSummary(
      id: claimId,
      claimNumber: claimNumber,
      driverUid: draft.driverUid,
      driverName: draft.answers['insured_name']?.toString() ?? 'Driver',
      plateKey: draft.answers['plate_closeup']?.toString() ?? '12345 116 16',
      vehicleLabel:
          draft.answers['vehicle']?.toString() ?? 'Registered Vehicle',
      insurerId: 'ins_saa',
      branchId: 'br_algiers_centre',
      status: ClaimStatus.underReview,
      statusUpdatedAt: now,
      accidentAt: now.subtract(const Duration(hours: 2)),
      submittedAt: now,
      deadlineAt: now.add(const Duration(days: 5)),
      evidenceCount: draft.evidenceSlots.values.fold(
        0,
        (acc, l) => acc + l.length,
      ),
      createdAt: now,
      updatedAt: now,
    );

    await _ref.read(claimsRepositoryProvider).saveClaim(claim);
    await _ref.read(claimDraftRepositoryProvider).deleteDraft(draft.id);
    try {
      await _ref
          .read(deadlineNotificationServiceProvider)
          .cancelForTarget('draft:${draft.id}');
    } catch (_) {}

    return Ok(
      SubmissionLaunchResult(
        draftId: draft.id,
        clientRequestId: draft.clientRequestId,
        claimNumber: claimNumber,
        serverClaimId: claimId,
        isSent: true,
      ),
    );
  }

  static final RegExp _uuidV4Regex = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  static String _ensureUuid(String raw) {
    if (_uuidV4Regex.hasMatch(raw)) return raw.toLowerCase();
    return generateUuidV4();
  }
}

final claimSubmissionFacadeProvider = Provider<ClaimSubmissionFacade>((ref) {
  return ClaimSubmissionFacade(ref);
});
