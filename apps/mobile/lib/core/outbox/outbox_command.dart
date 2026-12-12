import 'dart:convert';
import 'dart:math';

import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/outbox/commands/attach_evidence_command.dart';
import 'package:mobile/core/outbox/commands/submit_claim_command.dart';
import 'package:mobile/core/outbox/commands/upload_evidence_command.dart';
import 'package:mobile/core/result/result.dart';

final class SubmittedClaimReceipt {
  const SubmittedClaimReceipt({
    required this.claimId,
    required this.claimNumber,
    required this.status,
    required this.submittedAtIso,
    required this.deadlineDays,
    this.deadlineAtIso,
  });

  factory SubmittedClaimReceipt.fromJson(Map<String, dynamic> json) {
    return SubmittedClaimReceipt(
      claimId: json['claimId']?.toString() ?? '',
      claimNumber: json['claimNumber']?.toString() ?? '',
      status: json['status']?.toString() ?? 'submitted',
      submittedAtIso: json['submittedAt']?.toString() ?? '',
      deadlineDays: (json['deadlineDays'] as num?)?.toInt() ?? 7,
      deadlineAtIso: json['deadlineAt']?.toString(),
    );
  }

  final String claimId;
  final String claimNumber;
  final String status;
  final String submittedAtIso;
  final int deadlineDays;
  final String? deadlineAtIso;

  Map<String, dynamic> toJson() => {
        'claimId': claimId,
        'claimNumber': claimNumber,
        'status': status,
        'submittedAt': submittedAtIso,
        'deadlineDays': deadlineDays,
        if (deadlineAtIso != null) 'deadlineAt': deadlineAtIso,
      };
}

abstract interface class CommandTransport {

  Future<Result<String>> uploadEvidence({
    required String evidenceId,
    required String uid,
  });

  Future<Result<SubmittedClaimReceipt>> submitClaim({
    required Map<String, dynamic> payload,
    required String idempotencyKey,
  });

  Future<Result<void>> attachEvidence({
    required String claimId,
    required String uid,
    required List<String> evidenceIds,
    required String slotKey,
    required String category,
    required String idempotencyKey,
    String? notes,
  });
}

final class OutboxSideEffects {
  const OutboxSideEffects({
    required this.markEvidenceState,
    required this.markDraftSent,
    this.onEntitlementBlocked,
    this.onEvidenceAttached,
    this.onAttachRejected,
    this.onCommandDoneCallback,
  });

  final Future<void> Function({
    required String evidenceId,
    required String uploadState,
    String? stagingPath,
    int? incrementAttempts,
  }) markEvidenceState;

  final Future<void> Function({
    required String draftId,
    required SubmittedClaimReceipt receipt,
  }) markDraftSent;

  final Future<void> Function({
    required String draftId,
    required String reason,
  })? onEntitlementBlocked;

  final Future<void> Function({
    required String claimId,
    required List<String> evidenceIds,
  })? onEvidenceAttached;

  final Future<void> Function({
    required String claimId,
    required List<String> evidenceIds,
    required Failure failure,
  })? onAttachRejected;

  final Future<void> Function()? onCommandDoneCallback;
}

abstract class OutboxCommand {
  const OutboxCommand({
    required this.id,
    required this.idempotencyKey,
    required this.attempts,
    required this.createdAt,
  });

  static const String typeUploadEvidence = 'UploadEvidence';
  static const String typeSubmitClaim = 'SubmitClaim';
  static const String typeAttachEvidence = 'AttachEvidence';

  final String id;
  final String idempotencyKey;
  final int attempts;
  final DateTime createdAt;

  String get type;

  String? get draftId;

  Map<String, dynamic> toPayload();

  Future<Result<void>> execute(
    CommandTransport transport,
    OutboxSideEffects effects,
  );

  static OutboxCommand fromStored({
    required String id,
    required String type,
    required String payloadJson,
    required String idempotencyKey,
    required int attempts,
    required DateTime createdAt,
  }) {
    final decoded = jsonDecode(payloadJson);
    final payload = decoded is Map
        ? Map<String, dynamic>.from(decoded)
        : const <String, dynamic>{};

    switch (type) {
      case typeUploadEvidence:
        return UploadEvidenceCommand.fromPayload(
          id: id,
          idempotencyKey: idempotencyKey,
          attempts: attempts,
          createdAt: createdAt,
          payload: payload,
        );
      case typeSubmitClaim:
        return SubmitClaimCommand.fromPayload(
          id: id,
          idempotencyKey: idempotencyKey,
          attempts: attempts,
          createdAt: createdAt,
          payload: payload,
        );
      case typeAttachEvidence:
        return AttachEvidenceCommand.fromPayload(
          id: id,
          idempotencyKey: idempotencyKey,
          attempts: attempts,
          createdAt: createdAt,
          payload: payload,
        );
      default:
        throw ArgumentError.value(type, 'type', 'Unknown outbox command type');
    }
  }
}

final class OutboxRetryPolicy {
  const OutboxRetryPolicy._();

  static const int maxAttempts = 8;
  static const int baseDelaySeconds = 5;
  static const int maxDelaySeconds = 300;
  static const double jitterFactor = 0.2;

  static bool isRetryable(Failure failure) {
    return switch (failure) {
      NetworkFailure() ||
      TimeoutFailure() ||
      RateLimitedFailure() ||
      MaintenanceFailure() ||
      UnknownFailure() =>
        true,
      _ => false,
    };
  }

  static String serializeFailure(Failure failure) {
    if (failure is EntitlementFailure) {
      return 'entitlement_required:${failure.feature}';
    }
    if (failure is ValidationFailure) {
      return 'validation_failed:${failure.fields.keys.join(',')}';
    }
    final detail = failure.cause?.toString();
    return detail == null || detail.isEmpty
        ? failure.code
        : '${failure.code}:$detail';
  }

  static Duration computeDelay(
    int nextAttempt, {
    Random? random,
  }) {
    final effectiveAttempt = nextAttempt < 1 ? 1 : nextAttempt;
    final exp = min(effectiveAttempt - 1, 10);
    final rawSec = min(maxDelaySeconds, baseDelaySeconds * (1 << exp));
    final rng = random ?? Random();
    final jitter = 1.0 + ((rng.nextDouble() * 2.0) - 1.0) * jitterFactor;
    final millis = (rawSec * 1000 * jitter).round().clamp(1000, 360000);
    return Duration(milliseconds: millis);
  }
}
