import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/result/result.dart';

final class UploadEvidenceCommand extends OutboxCommand {
  const UploadEvidenceCommand({
    required super.id,
    required super.idempotencyKey,
    required super.attempts,
    required super.createdAt,
    required this.evidenceId,
    required this.uid,
    this.claimDraftId,
  });

  factory UploadEvidenceCommand.fromPayload({
    required String id,
    required String idempotencyKey,
    required int attempts,
    required DateTime createdAt,
    required Map<String, dynamic> payload,
  }) {
    return UploadEvidenceCommand(
      id: id,
      idempotencyKey: idempotencyKey,
      attempts: attempts,
      createdAt: createdAt,
      evidenceId: payload['evidenceId']?.toString() ?? '',
      uid: payload['uid']?.toString() ?? '',
      claimDraftId: payload['draftId']?.toString(),
    );
  }

  final String evidenceId;
  final String uid;
  final String? claimDraftId;

  @override
  String get type => OutboxCommand.typeUploadEvidence;

  @override
  String? get draftId => claimDraftId;

  @override
  Map<String, dynamic> toPayload() => {
        'evidenceId': evidenceId,
        'uid': uid,
        if (claimDraftId != null) 'draftId': claimDraftId,
      };

  @override
  Future<Result<void>> execute(
    CommandTransport transport,
    OutboxSideEffects effects,
  ) async {
    await effects.markEvidenceState(
      evidenceId: evidenceId,
      uploadState: 'uploading',
    );

    final result = await transport.uploadEvidence(
      evidenceId: evidenceId,
      uid: uid,
    );

    return result.when(
      ok: (stagingPath) async {
        await effects.markEvidenceState(
          evidenceId: evidenceId,
          uploadState: 'uploaded',
          stagingPath: stagingPath,
        );
        return const Ok(null);
      },
      err: (failure) async {
        final nextState = failure is NotFoundFailure ? 'failed' : 'local';
        await effects.markEvidenceState(
          evidenceId: evidenceId,
          uploadState: nextState,
          incrementAttempts: 1,
        );
        return Err(failure);
      },
    );
  }
}
