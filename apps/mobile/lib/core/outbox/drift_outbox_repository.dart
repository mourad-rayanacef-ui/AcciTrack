import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';

final class DriftOutboxRepository implements OutboxRepository {
  DriftOutboxRepository({required AppDatabase db}) : _db = db;

  final AppDatabase _db;

  @override
  Future<void> enqueue(List<OutboxEnqueueRequest> requests) async {
    if (requests.isEmpty) return;

    await _db.transaction(() async {
      for (final req in requests) {
        final cmd = req.command;
        final existing = await (_db.select(_db.outboxTable)
              ..where((t) => t.idempotencyKey.equals(cmd.idempotencyKey))
              ..limit(1))
            .getSingleOrNull();

        if (existing == null) {
          final createdSec = cmd.createdAt.millisecondsSinceEpoch ~/ 1000;
          await _db.into(_db.outboxTable).insert(
                OutboxTableCompanion.insert(
                  id: cmd.id,
                  type: cmd.type,
                  payloadJson: jsonEncode(cmd.toPayload()),
                  state: 'pending',
                  attempts: Value(cmd.attempts),
                  nextAttemptAt: createdSec,
                  idempotencyKey: cmd.idempotencyKey,
                  createdAt: createdSec,
                ),
              );
        }

        final targetCommandId = existing?.id ?? cmd.id;
        for (final depId in req.dependsOnIds) {
          await _db.into(_db.outboxDependencyTable).insert(
                OutboxDependencyTableCompanion.insert(
                  commandId: targetCommandId,
                  dependsOnId: depId,
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }
    });
  }

  @override
  Future<int> recoverInterrupted() {
    return (_db.update(_db.outboxTable)
          ..where((t) => t.state.equals('running')))
        .write(const OutboxTableCompanion(state: Value('pending')));
  }

  @override
  Future<List<OutboxRecord>> claimReadyCommands({
    required DateTime now,
    int limit = 10,
  }) {
    final nowSec = now.millisecondsSinceEpoch ~/ 1000;

    return _db.transaction(() async {
      final candidates = await (_db.select(_db.outboxTable)
            ..where(
              (t) =>
                  t.state.equals('pending') &
                  t.nextAttemptAt.isSmallerOrEqualValue(nowSec),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
            ..limit(limit * 4))
          .get();

      if (candidates.isEmpty) return const [];

      final candidateIds = candidates.map((e) => e.id).toList();
      final deps = await (_db.select(_db.outboxDependencyTable)
            ..where((t) => t.commandId.isIn(candidateIds)))
          .get();

      final blockerIdsByCommand = <String, List<String>>{};
      final allDepTargetIds = <String>{};
      for (final d in deps) {
        blockerIdsByCommand
            .putIfAbsent(d.commandId, () => [])
            .add(d.dependsOnId);
        allDepTargetIds.add(d.dependsOnId);
      }

      final depStates = <String, String>{};
      if (allDepTargetIds.isNotEmpty) {
        final depRows = await (_db.select(_db.outboxTable)
              ..where((t) => t.id.isIn(allDepTargetIds.toList())))
            .get();
        for (final r in depRows) {
          depStates[r.id] = r.state;
        }
      }

      final claimed = <OutboxRecord>[];
      for (final row in candidates) {
        if (claimed.length >= limit) break;
        final blockers = blockerIdsByCommand[row.id] ?? const [];
        final allDepsDone = blockers.every((id) => depStates[id] == 'done');
        if (!allDepsDone) continue;

        await (_db.update(_db.outboxTable)..where((t) => t.id.equals(row.id)))
            .write(const OutboxTableCompanion(state: Value('running')));

        claimed.add(
          _toRecord(
            OutboxEntry(
              id: row.id,
              type: row.type,
              payloadJson: row.payloadJson,
              state: 'running',
              attempts: row.attempts,
              nextAttemptAt: row.nextAttemptAt,
              lastError: row.lastError,
              idempotencyKey: row.idempotencyKey,
              createdAt: row.createdAt,
            ),
          ),
        );
      }

      return claimed;
    });
  }

  @override
  Future<void> markDone(String commandId) async {
    await (_db.update(_db.outboxTable)..where((t) => t.id.equals(commandId)))
        .write(
      const OutboxTableCompanion(
        state: Value('done'),
        lastError: Value(null),
      ),
    );
  }

  @override
  Future<void> scheduleRetry(
    String commandId, {
    required int attempts,
    required DateTime nextAttemptAt,
    required String lastError,
  }) async {
    final nextSec = nextAttemptAt.millisecondsSinceEpoch ~/ 1000;
    await (_db.update(_db.outboxTable)..where((t) => t.id.equals(commandId)))
        .write(
      OutboxTableCompanion(
        state: const Value('pending'),
        attempts: Value(attempts),
        nextAttemptAt: Value(nextSec),
        lastError: Value(lastError),
      ),
    );
  }

  @override
  Future<void> markFailed(
    String commandId, {
    required int attempts,
    required String lastError,
  }) async {
    await (_db.update(_db.outboxTable)..where((t) => t.id.equals(commandId)))
        .write(
      OutboxTableCompanion(
        state: const Value('failed'),
        attempts: Value(attempts),
        lastError: Value(lastError),
      ),
    );
  }

  @override
  Future<void> retryCommand(String commandId, {required DateTime now}) async {
    final nowSec = now.millisecondsSinceEpoch ~/ 1000;
    await (_db.update(_db.outboxTable)..where((t) => t.id.equals(commandId)))
        .write(
      OutboxTableCompanion(
        state: const Value('pending'),
        attempts: const Value(0),
        nextAttemptAt: Value(nowSec),
        lastError: const Value(null),
      ),
    );
  }

  @override
  Future<void> retryDraftCommands(
    String draftId, {
    required DateTime now,
  }) async {
    final nowSec = now.millisecondsSinceEpoch ~/ 1000;
    final rows = await _db.select(_db.outboxTable).get();
    for (final row in rows) {
      if (row.state != 'failed' && row.state != 'pending') continue;
      if (!_matchesDraftId(row.payloadJson, draftId)) continue;
      if (row.state == 'failed') {
        await (_db.update(_db.outboxTable)..where((t) => t.id.equals(row.id)))
            .write(
          OutboxTableCompanion(
            state: const Value('pending'),
            attempts: const Value(0),
            nextAttemptAt: Value(nowSec),
            lastError: const Value(null),
          ),
        );
      }
    }
  }

  @override
  Future<List<OutboxRecord>> getAllCommands() async {
    final rows = await (_db.select(_db.outboxTable)
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .get();
    return rows.map(_toRecord).toList();
  }

  @override
  Stream<List<OutboxRecord>> watchAllCommands() {
    final query = _db.select(_db.outboxTable)
      ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]);
    return query.watch().map((rows) => rows.map(_toRecord).toList());
  }

  @override
  Future<void> updateEvidenceState({
    required String evidenceId,
    required String uploadState,
    String? stagingPath,
    int? incrementAttempts,
  }) async {
    await _db.transaction(() async {
      final current = await (_db.select(_db.evidenceTable)
            ..where((t) => t.id.equals(evidenceId))
            ..limit(1))
          .getSingleOrNull();
      if (current == null) return;

      await (_db.update(_db.evidenceTable)
            ..where((t) => t.id.equals(evidenceId)))
          .write(
        EvidenceTableCompanion(
          uploadState: Value(uploadState),
          stagingPath: stagingPath != null
              ? Value(stagingPath)
              : const Value.absent(),
          attempts: incrementAttempts != null
              ? Value(current.attempts + incrementAttempts)
              : const Value.absent(),
        ),
      );
    });
  }

  @override
  Future<void> markDraftSent({
    required String draftId,
    required String serverClaimId,
    required DateTime updatedAt,
  }) async {
    final updatedSec = updatedAt.millisecondsSinceEpoch ~/ 1000;
    await (_db.update(_db.claimDraftTable)..where((t) => t.id.equals(draftId)))
        .write(
      ClaimDraftTableCompanion(
        status: const Value('sent'),
        serverClaimId: Value(serverClaimId),
        updatedAt: Value(updatedSec),
      ),
    );
  }

  bool _matchesDraftId(String payloadJson, String draftId) {
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is Map) {
        return decoded['draftId']?.toString() == draftId;
      }
    } catch (_) {}
    return false;
  }

  OutboxRecord _toRecord(OutboxEntry row) {
    return OutboxRecord(
      id: row.id,
      type: row.type,
      payloadJson: row.payloadJson,
      state: row.state,
      attempts: row.attempts,
      nextAttemptAt: DateTime.fromMillisecondsSinceEpoch(
        row.nextAttemptAt * 1000,
      ),
      lastError: row.lastError,
      idempotencyKey: row.idempotencyKey,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt * 1000),
    );
  }
}
