import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/result/result.dart';

final class AttachEvidenceCommand extends OutboxCommand {
  const AttachEvidenceCommand({
    required super.id,
    required super.idempotencyKey,
    required super.attempts,
    required super.createdAt,
    required this.claimId,
    required this.uid,
    required this.evidenceIds,
    this.slotKey = 'added_later',
    this.category = 'document',
    this.notes,
  });

  factory AttachEvidenceCommand.fromPayload({
    required String id,
    required String idempotencyKey,
    required int attempts,
    required DateTime createdAt,
    required Map<String, dynamic> payload,
  }) {
    final rawIds = payload['evidenceIds'];
    final ids = rawIds is List
        ? rawIds.map((e) => e.toString()).toList(growable: false)
        : const <String>[];

    return AttachEvidenceCommand(
      id: id,
      idempotencyKey: idempotencyKey,
      attempts: attempts,
      createdAt: createdAt,
      claimId: payload['claimId']?.toString() ?? '',
      uid: payload['uid']?.toString() ?? '',
      evidenceIds: ids,
      slotKey: payload['slotKey']?.toString() ?? 'added_later',
      category: payload['category']?.toString() ?? 'document',
      notes: payload['notes']?.toString(),
    );
  }

  final String claimId;
  final String uid;
  final List<String> evidenceIds;
  final String slotKey;
  final String category;
  final String? notes;

  @override
  String get type => OutboxCommand.typeAttachEvidence;

  @override
  String? get draftId => null;

  @override
  Map<String, dynamic> toPayload() => {
        'claimId': claimId,
        'uid': uid,
        'evidenceIds': evidenceIds,
        'slotKey': slotKey,
        'category': category,
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      };

  @override
  Future<Result<void>> execute(
    CommandTransport transport,
    OutboxSideEffects effects,
  ) async {
    final result = await transport.attachEvidence(
      claimId: claimId,
      uid: uid,
      evidenceIds: evidenceIds,
      slotKey: slotKey,
      category: category,
      notes: notes,
      idempotencyKey: idempotencyKey,
    );

    return result.when(
      ok: (_) async {
        final cb = effects.onEvidenceAttached;
        if (cb != null) {
          await cb(claimId: claimId, evidenceIds: evidenceIds);
        }
        return const Ok(null);
      },
      err: (failure) async {
        if (!OutboxRetryPolicy.isRetryable(failure)) {
          final rej = effects.onAttachRejected;
          if (rej != null) {
            await rej(
              claimId: claimId,
              evidenceIds: evidenceIds,
              failure: failure,
            );
          }
        }
        return Err(failure);
      },
    );
  }
}
