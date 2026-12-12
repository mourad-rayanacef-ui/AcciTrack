import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/result/result.dart';

final class SubmitClaimCommand extends OutboxCommand {
  const SubmitClaimCommand({
    required super.id,
    required super.idempotencyKey,
    required super.attempts,
    required super.createdAt,
    required this.claimDraftId,
    required this.payload,
  });

  factory SubmitClaimCommand.fromPayload({
    required String id,
    required String idempotencyKey,
    required int attempts,
    required DateTime createdAt,
    required Map<String, dynamic> payload,
  }) {
    return SubmitClaimCommand(
      id: id,
      idempotencyKey: idempotencyKey,
      attempts: attempts,
      createdAt: createdAt,
      claimDraftId: payload['draftId']?.toString() ?? '',
      payload: Map<String, dynamic>.from(payload),
    );
  }

  final String claimDraftId;
  final Map<String, dynamic> payload;

  @override
  String get type => OutboxCommand.typeSubmitClaim;

  @override
  String? get draftId => claimDraftId;

  @override
  Map<String, dynamic> toPayload() => Map<String, dynamic>.from(payload);

  @override
  Future<Result<void>> execute(
    CommandTransport transport,
    OutboxSideEffects effects,
  ) async {
    final callPayload = Map<String, dynamic>.from(payload)..remove('draftId');
    final result = await transport.submitClaim(
      payload: callPayload,
      idempotencyKey: idempotencyKey,
    );

    return result.when(
      ok: (receipt) async {
        await effects.markDraftSent(
          draftId: claimDraftId,
          receipt: receipt,
        );
        return const Ok(null);
      },
      err: (failure) async {
        if (failure is EntitlementFailure &&
            effects.onEntitlementBlocked != null) {
          await effects.onEntitlementBlocked!(
            draftId: claimDraftId,
            reason: failure.feature,
          );
        }
        return Err(failure);
      },
    );
  }
}
