import 'package:mobile/core/outbox/outbox_command.dart';

final class OutboxRecord {
  const OutboxRecord({
    required this.id,
    required this.type,
    required this.payloadJson,
    required this.state,
    required this.attempts,
    required this.nextAttemptAt,
    required this.idempotencyKey,
    required this.createdAt,
    this.lastError,
  });

  final String id;
  final String type;
  final String payloadJson;
  final String state;
  final int attempts;
  final DateTime nextAttemptAt;
  final String? lastError;
  final String idempotencyKey;
  final DateTime createdAt;

  OutboxCommand toCommand() {
    return OutboxCommand.fromStored(
      id: id,
      type: type,
      payloadJson: payloadJson,
      idempotencyKey: idempotencyKey,
      attempts: attempts,
      createdAt: createdAt,
    );
  }
}

final class OutboxEnqueueRequest {
  const OutboxEnqueueRequest({
    required this.command,
    this.dependsOnIds = const [],
  });

  final OutboxCommand command;
  final List<String> dependsOnIds;
}

abstract interface class OutboxRepository {

  Future<void> enqueue(List<OutboxEnqueueRequest> requests);

  Future<int> recoverInterrupted();

  Future<List<OutboxRecord>> claimReadyCommands({
    required DateTime now,
    int limit = 10,
  });

  Future<void> markDone(String commandId);

  Future<void> scheduleRetry(
    String commandId, {
    required int attempts,
    required DateTime nextAttemptAt,
    required String lastError,
  });

  Future<void> markFailed(
    String commandId, {
    required int attempts,
    required String lastError,
  });

  Future<void> retryCommand(String commandId, {required DateTime now});

  Future<void> retryDraftCommands(String draftId, {required DateTime now});

  Future<List<OutboxRecord>> getAllCommands();

  Stream<List<OutboxRecord>> watchAllCommands();

  Future<void> updateEvidenceState({
    required String evidenceId,
    required String uploadState,
    String? stagingPath,
    int? incrementAttempts,
  });

  Future<void> markDraftSent({
    required String draftId,
    required String serverClaimId,
    required DateTime updatedAt,
  });
}
