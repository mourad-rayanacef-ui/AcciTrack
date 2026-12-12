import 'dart:async';
import 'dart:convert';

import 'package:mobile/core/outbox/outbox_repository.dart';

final class FakeOutboxRepository implements OutboxRepository {
  final Map<String, OutboxRecord> _records = {};
  final Map<String, List<String>> _dependencies = {};
  final _controller = StreamController<List<OutboxRecord>>.broadcast();

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(_sorted());
    }
  }

  List<OutboxRecord> _sorted() {
    final list = _records.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return List<OutboxRecord>.unmodifiable(list);
  }

  @override
  Future<void> enqueue(List<OutboxEnqueueRequest> requests) async {
    for (final req in requests) {
      final cmd = req.command;
      final already = _records.values.any(
        (r) => r.idempotencyKey == cmd.idempotencyKey,
      );
      if (!already) {
        _records[cmd.id] = OutboxRecord(
          id: cmd.id,
          type: cmd.type,
          payloadJson: jsonEncode(cmd.toPayload()),
          state: 'pending',
          attempts: cmd.attempts,
          nextAttemptAt: cmd.createdAt,
          idempotencyKey: cmd.idempotencyKey,
          createdAt: cmd.createdAt,
        );
      }
      if (req.dependsOnIds.isNotEmpty) {
        _dependencies[cmd.id] = List<String>.from(req.dependsOnIds);
      }
    }
    _emit();
  }

  @override
  Future<int> recoverInterrupted() async {
    var count = 0;
    for (final entry in _records.entries.toList()) {
      if (entry.value.state == 'running') {
        _records[entry.key] = OutboxRecord(
          id: entry.value.id,
          type: entry.value.type,
          payloadJson: entry.value.payloadJson,
          state: 'pending',
          attempts: entry.value.attempts,
          nextAttemptAt: entry.value.nextAttemptAt,
          lastError: entry.value.lastError,
          idempotencyKey: entry.value.idempotencyKey,
          createdAt: entry.value.createdAt,
        );
        count += 1;
      }
    }
    if (count > 0) _emit();
    return count;
  }

  @override
  Future<List<OutboxRecord>> claimReadyCommands({
    required DateTime now,
    int limit = 10,
  }) async {
    final claimed = <OutboxRecord>[];
    for (final rec in _sorted()) {
      if (claimed.length >= limit) break;
      if (rec.state != 'pending') continue;
      if (rec.nextAttemptAt.isAfter(now)) continue;
      final deps = _dependencies[rec.id] ?? const [];
      final ready = deps.every((id) => _records[id]?.state == 'done');
      if (!ready) continue;

      final running = OutboxRecord(
        id: rec.id,
        type: rec.type,
        payloadJson: rec.payloadJson,
        state: 'running',
        attempts: rec.attempts,
        nextAttemptAt: rec.nextAttemptAt,
        lastError: rec.lastError,
        idempotencyKey: rec.idempotencyKey,
        createdAt: rec.createdAt,
      );
      _records[rec.id] = running;
      claimed.add(running);
    }
    if (claimed.isNotEmpty) _emit();
    return claimed;
  }

  @override
  Future<void> markDone(String commandId) async {
    final rec = _records[commandId];
    if (rec == null) return;
    _records[commandId] = OutboxRecord(
      id: rec.id,
      type: rec.type,
      payloadJson: rec.payloadJson,
      state: 'done',
      attempts: rec.attempts,
      nextAttemptAt: rec.nextAttemptAt,
      idempotencyKey: rec.idempotencyKey,
      createdAt: rec.createdAt,
    );
    _emit();
  }

  @override
  Future<void> scheduleRetry(
    String commandId, {
    required int attempts,
    required DateTime nextAttemptAt,
    required String lastError,
  }) async {
    final rec = _records[commandId];
    if (rec == null) return;
    _records[commandId] = OutboxRecord(
      id: rec.id,
      type: rec.type,
      payloadJson: rec.payloadJson,
      state: 'pending',
      attempts: attempts,
      nextAttemptAt: nextAttemptAt,
      lastError: lastError,
      idempotencyKey: rec.idempotencyKey,
      createdAt: rec.createdAt,
    );
    _emit();
  }

  @override
  Future<void> markFailed(
    String commandId, {
    required int attempts,
    required String lastError,
  }) async {
    final rec = _records[commandId];
    if (rec == null) return;
    _records[commandId] = OutboxRecord(
      id: rec.id,
      type: rec.type,
      payloadJson: rec.payloadJson,
      state: 'failed',
      attempts: attempts,
      nextAttemptAt: rec.nextAttemptAt,
      lastError: lastError,
      idempotencyKey: rec.idempotencyKey,
      createdAt: rec.createdAt,
    );
    _emit();
  }

  @override
  Future<void> retryCommand(String commandId, {required DateTime now}) async {
    final rec = _records[commandId];
    if (rec == null) return;
    _records[commandId] = OutboxRecord(
      id: rec.id,
      type: rec.type,
      payloadJson: rec.payloadJson,
      state: 'pending',
      attempts: 0,
      nextAttemptAt: now,
      idempotencyKey: rec.idempotencyKey,
      createdAt: rec.createdAt,
    );
    _emit();
  }

  @override
  Future<void> retryDraftCommands(
    String draftId, {
    required DateTime now,
  }) async {
    var changed = false;
    for (final rec in _records.values.toList()) {
      if (rec.state != 'failed') continue;
      if (!_matchesDraftId(rec.payloadJson, draftId)) continue;
      _records[rec.id] = OutboxRecord(
        id: rec.id,
        type: rec.type,
        payloadJson: rec.payloadJson,
        state: 'pending',
        attempts: 0,
        nextAttemptAt: now,
        idempotencyKey: rec.idempotencyKey,
        createdAt: rec.createdAt,
      );
      changed = true;
    }
    if (changed) _emit();
  }

  @override
  Future<List<OutboxRecord>> getAllCommands() async => _sorted();

  @override
  Stream<List<OutboxRecord>> watchAllCommands() => _controller.stream;

  @override
  Future<void> updateEvidenceState({
    required String evidenceId,
    required String uploadState,
    String? stagingPath,
    int? incrementAttempts,
  }) async {}

  @override
  Future<void> markDraftSent({
    required String draftId,
    required String serverClaimId,
    required DateTime updatedAt,
  }) async {}

  bool _matchesDraftId(String payloadJson, String draftId) {
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is Map) {
        return decoded['draftId']?.toString() == draftId;
      }
    } catch (_) {}
    return false;
  }

  void dispose() {
    _controller.close();
  }
}
