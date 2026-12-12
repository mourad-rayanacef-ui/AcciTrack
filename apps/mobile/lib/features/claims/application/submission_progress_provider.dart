import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_providers.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';

enum SubmissionStatus {
  queuedOffline,
  sending,
  sent,
  entitlementBlocked,
  failed,
}

final class SubmissionProgress {
  const SubmissionProgress({
    required this.draftId,
    required this.uploadedCount,
    required this.totalUploads,
    required this.status,
    this.claimNumber,
    this.serverClaimId,
    this.lastError,
  });

  final String draftId;
  final int uploadedCount;
  final int totalUploads;
  final SubmissionStatus status;
  final String? claimNumber;
  final String? serverClaimId;
  final String? lastError;

  double get fraction {
    if (status == SubmissionStatus.sent) return 1;
    final totalSteps = totalUploads + 1;
    if (totalSteps <= 0) return 0;
    return (uploadedCount / totalSteps).clamp(0, 0.95);
  }
}

String? _extractDraftId(OutboxRecord record) {
  try {
    final decoded = jsonDecode(record.payloadJson);
    if (decoded is Map) {
      return decoded['draftId']?.toString();
    }
  } catch (_) {}
  return null;
}

final outboxCommandsStreamProvider = StreamProvider<List<OutboxRecord>>((ref) {
  final repo = ref.watch(outboxRepositoryProvider);
  Future<List<OutboxRecord>> initial() => repo.getAllCommands();
  return () async* {
    yield await initial();
    yield* repo.watchAllCommands();
  }();
});

final submissionProgressProvider =
    FutureProvider.autoDispose.family<SubmissionProgress, String>(
  (ref, draftId) async {
    final commands = ref.watch(outboxCommandsStreamProvider).valueOrNull ??
        await ref.read(outboxRepositoryProvider).getAllCommands();
    final isOnline = ref.watch(isOnlineProvider);
    final wifiOnly = ref.watch(outboxWifiOnlyProvider);
    final isOnWifi = ref.watch(connectivityServiceProvider).isOnWifi;
    final inMemReceipts = ref.watch(submissionReceiptsProvider);

    final draftRes =
        await ref.read(claimDraftRepositoryProvider).getDraftById(draftId);
    final draft = draftRes.valueOrNull;

    var receipt = inMemReceipts[draftId];
    if (receipt == null) {
      final kvCache = ref.read(kvCacheStoreProvider);
      if (kvCache != null) {
        final raw = await kvCache.get(
          submissionReceiptCacheKey(draftId),
          allowStale: true,
        );
        if (raw != null) {
          try {
            receipt = SubmittedClaimReceipt.fromJson(
              jsonDecode(raw) as Map<String, dynamic>,
            );
          } catch (_) {}
        }
      }
    }

    return buildSubmissionProgress(
      draftId: draftId,
      draft: draft,
      commands: commands,
      receipt: receipt,
      isOnline: isOnline,
      isWifiBlocked: wifiOnly && !isOnWifi,
    );
  },
);

final queuedSubmissionsProvider =
    FutureProvider<List<SubmissionProgress>>((ref) async {
  final ownerUid = resolveDraftOwnerUid(ref);
  final commands = ref.watch(outboxCommandsStreamProvider).valueOrNull ??
      await ref.read(outboxRepositoryProvider).getAllCommands();
  final isOnline = ref.watch(isOnlineProvider);
  final wifiOnly = ref.watch(outboxWifiOnlyProvider);
  final isOnWifi = ref.watch(connectivityServiceProvider).isOnWifi;
  final inMemReceipts = ref.watch(submissionReceiptsProvider);

  final queuedDrafts = await ref
      .read(claimDraftRepositoryProvider)
      .watchQueuedDrafts(ownerUid: ownerUid)
      .first;

  return [
    for (final draft in queuedDrafts)
      buildSubmissionProgress(
        draftId: draft.id,
        draft: draft,
        commands: commands,
        receipt: inMemReceipts[draft.id],
        isOnline: isOnline,
        isWifiBlocked: wifiOnly && !isOnWifi,
      ),
  ];
});

SubmissionProgress buildSubmissionProgress({
  required String draftId,
  required ClaimDraft? draft,
  required List<OutboxRecord> commands,
  required SubmittedClaimReceipt? receipt,
  required bool isOnline,
  required bool isWifiBlocked,
}) {
  final matching =
      commands.where((c) => _extractDraftId(c) == draftId).toList();
  final uploads = matching
      .where((c) => c.type == OutboxCommand.typeUploadEvidence)
      .toList();
  final submitCmd = matching
      .where((c) => c.type == OutboxCommand.typeSubmitClaim)
      .firstOrNull;

  final uploadedCount = uploads.where((c) => c.state == 'done').length;
  final totalUploads = uploads.length;

  if (draft?.status == 'sent' ||
      submitCmd?.state == 'done' ||
      receipt != null) {
    return SubmissionProgress(
      draftId: draftId,
      uploadedCount: totalUploads,
      totalUploads: totalUploads,
      status: SubmissionStatus.sent,
      claimNumber: receipt?.claimNumber,
      serverClaimId: receipt?.claimId ?? draft?.serverClaimId,
    );
  }

  final failedCmds = matching.where((c) => c.state == 'failed').toList();
  if (failedCmds.isNotEmpty) {
    final errMsg = failedCmds.first.lastError ?? '';
    final isEntitlement = errMsg.startsWith('entitlement_required');
    return SubmissionProgress(
      draftId: draftId,
      uploadedCount: uploadedCount,
      totalUploads: totalUploads,
      status: isEntitlement
          ? SubmissionStatus.entitlementBlocked
          : SubmissionStatus.failed,
      lastError: errMsg,
    );
  }

  if (!isOnline || isWifiBlocked) {
    return SubmissionProgress(
      draftId: draftId,
      uploadedCount: uploadedCount,
      totalUploads: totalUploads,
      status: SubmissionStatus.queuedOffline,
    );
  }

  return SubmissionProgress(
    draftId: draftId,
    uploadedCount: uploadedCount,
    totalUploads: totalUploads,
    status: SubmissionStatus.sending,
  );
}
