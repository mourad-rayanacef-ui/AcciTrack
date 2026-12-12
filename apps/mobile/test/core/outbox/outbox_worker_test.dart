import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/outbox/commands/submit_claim_command.dart';
import 'package:mobile/core/outbox/commands/upload_evidence_command.dart';
import 'package:mobile/core/outbox/drift_outbox_repository.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/core/outbox/outbox_worker.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';

final class _InstrumentedTransport implements CommandTransport {
  int currentUploads = 0;
  int maxObservedParallelUploads = 0;
  final List<String> executionLog = [];
  final Map<String, Failure Function()> uploadFailures = {};
  Failure? submitFailure;

  @override
  Future<Result<String>> uploadEvidence({
    required String evidenceId,
    required String uid,
  }) async {
    currentUploads += 1;
    if (currentUploads > maxObservedParallelUploads) {
      maxObservedParallelUploads = currentUploads;
    }
    executionLog.add('upload:$evidenceId');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    currentUploads -= 1;

    final failFn = uploadFailures[evidenceId];
    if (failFn != null) {
      return Err(failFn());
    }
    return Ok('staging/$uid/$evidenceId.webp');
  }

  @override
  Future<Result<SubmittedClaimReceipt>> submitClaim({
    required Map<String, dynamic> payload,
    required String idempotencyKey,
  }) async {
    executionLog.add('submit:$idempotencyKey');
    if (submitFailure != null) {
      return Err(submitFailure!);
    }
    return const Ok(
      SubmittedClaimReceipt(
        claimId: 'clm_1',
        claimNumber: 'ACC-2026-000001',
        status: 'submitted',
        submittedAtIso: '2026-06-15T14:30:00Z',
        deadlineDays: 7,
      ),
    );
  }

  @override
  Future<Result<void>> attachEvidence({
    required String claimId,
    required String uid,
    required List<String> evidenceIds,
    required String slotKey,
    required String category,
    required String idempotencyKey,
    String? notes,
  }) async =>
      const Ok(null);
}

Future<void> _seedEvidenceAndDraft(
  AppDatabase db, {
  required String draftId,
  required List<String> evidenceIds,
  required DateTime now,
}) async {
  final sec = now.millisecondsSinceEpoch ~/ 1000;
  await db.into(db.claimDraftTable).insert(
        ClaimDraftTableCompanion.insert(
          id: draftId,
          ownerUid: 'usr_1',
          schemaId: 'claim_default',
          schemaVersion: 1,
          clientRequestId: 'req_$draftId',
          createdAt: sec,
          updatedAt: sec,
        ),
      );
  for (final evId in evidenceIds) {
    await db.into(db.evidenceTable).insert(
          EvidenceTableCompanion.insert(
            id: evId,
            ownerUid: 'usr_1',
            type: 'scene',
            webpPath: '/tmp/$evId.webp',
            thumbPath: '/tmp/${evId}_thumb.webp',
            sha256Original: 'a' * 64,
            sha256Webp: 'b' * 64,
            width: 1280,
            height: 720,
            sizeBytes: 90000,
            capturedAt: sec,
            createdAt: sec,
          ),
        );
  }
}

void main() {
  group('OutboxWorker & DriftOutboxRepository (S6.3)', () {
    test(
      'enforces dependencies and limits parallel uploads to max 2',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
        await _seedEvidenceAndDraft(
          db,
          draftId: 'd_1',
          evidenceIds: ['ev_1', 'ev_2', 'ev_3'],
          now: clock.now(),
        );

        final repo = DriftOutboxRepository(db: db);
        final transport = _InstrumentedTransport();
        final connectivity = FakeConnectivityService();

        final uploadIds = ['cmd_u1', 'cmd_u2', 'cmd_u3'];
        await repo.enqueue([
          for (var i = 0; i < 3; i++)
            OutboxEnqueueRequest(
              command: UploadEvidenceCommand(
                id: uploadIds[i],
                idempotencyKey: 'up_ev_${i + 1}',
                attempts: 0,
                createdAt: clock.now(),
                evidenceId: 'ev_${i + 1}',
                uid: 'usr_1',
                claimDraftId: 'd_1',
              ),
            ),
          OutboxEnqueueRequest(
            command: SubmitClaimCommand(
              id: 'cmd_sub',
              idempotencyKey: 'req_d_1',
              attempts: 0,
              createdAt: clock.now(),
              claimDraftId: 'd_1',
              payload: const {'draftId': 'd_1'},
            ),
            dependsOnIds: uploadIds,
          ),
        ]);

        final worker = OutboxWorker(
          repository: repo,
          transport: transport,
          connectivity: connectivity,
          clock: clock,
          random: Random(7),
        );

        final report = await worker.drain();
        expect(report.succeededCount, 4);
        expect(report.failedCount, 0);
        expect(transport.maxObservedParallelUploads, lessThanOrEqualTo(2));
        expect(transport.executionLog.last, 'submit:req_d_1');

        final cmds = await repo.getAllCommands();
        expect(cmds.every((c) => c.state == 'done'), isTrue);

        final draftRow = await (db.select(db.claimDraftTable)
              ..where((t) => t.id.equals('d_1')))
            .getSingle();
        expect(draftRow.status, 'sent');
        expect(draftRow.serverClaimId, 'clm_1');
      },
    );

    test(
      'backoff uses min(300s, 5s*2^(attempt-1)) +-20% jitter and fails at 8',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
        await _seedEvidenceAndDraft(
          db,
          draftId: 'd_backoff',
          evidenceIds: ['ev_b1'],
          now: clock.now(),
        );

        final repo = DriftOutboxRepository(db: db);
        final transport = _InstrumentedTransport()
          ..uploadFailures['ev_b1'] = () => const NetworkFailure();
        final connectivity = FakeConnectivityService();

        await repo.enqueue([
          OutboxEnqueueRequest(
            command: UploadEvidenceCommand(
              id: 'cmd_b1',
              idempotencyKey: 'up_ev_b1',
              attempts: 0,
              createdAt: clock.now(),
              evidenceId: 'ev_b1',
              uid: 'usr_1',
              claimDraftId: 'd_backoff',
            ),
          ),
        ]);

        final worker = OutboxWorker(
          repository: repo,
          transport: transport,
          connectivity: connectivity,
          clock: clock,
          random: Random(42),
        );

        for (var attempt = 1; attempt <= 7; attempt++) {
          final rep = await worker.drain();
          expect(rep.retriedCount, 1);

          final row = (await repo.getAllCommands()).single;
          expect(row.state, 'pending');
          expect(row.attempts, attempt);

          final expectedBaseSec = min(300, 5 * (1 << (attempt - 1)));
          final deltaSec =
              row.nextAttemptAt.difference(clock.now()).inMilliseconds / 1000.0;
          expect(deltaSec, greaterThanOrEqualTo(expectedBaseSec * 0.75));
          expect(deltaSec, lessThanOrEqualTo(expectedBaseSec * 1.25));

          clock.advance(Duration(seconds: expectedBaseSec + 100));
        }

        // 8th attempt permanently marks command failed.
        final finalReport = await worker.drain();
        expect(finalReport.failedCount, 1);
        final dead = (await repo.getAllCommands()).single;
        expect(dead.state, 'failed');
        expect(dead.attempts, 8);

        // Manual retry clears failure and succeeds when network recovers.
        transport.uploadFailures.clear();
        await repo.retryCommand('cmd_b1', now: clock.now());
        final recoverReport = await worker.drain();
        expect(recoverReport.succeededCount, 1);
        expect((await repo.getAllCommands()).single.state, 'done');
      },
    );

    test(
      'permanent failures do not retry and interrupted running rows recover',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
        await _seedEvidenceAndDraft(
          db,
          draftId: 'd_perm',
          evidenceIds: ['ev_p1', 'ev_p2'],
          now: clock.now(),
        );

        final repo = DriftOutboxRepository(db: db);
        final transport = _InstrumentedTransport()
          ..submitFailure = const ValidationFailure({'accident_at': 'invalid'});
        final connectivity = FakeConnectivityService();

        await repo.enqueue([
          OutboxEnqueueRequest(
            command: UploadEvidenceCommand(
              id: 'cmd_r1',
              idempotencyKey: 'up_ev_p1',
              attempts: 0,
              createdAt: clock.now(),
              evidenceId: 'ev_p1',
              uid: 'usr_1',
              claimDraftId: 'd_perm',
            ),
          ),
          OutboxEnqueueRequest(
            command: SubmitClaimCommand(
              id: 'cmd_perm',
              idempotencyKey: 'req_d_perm',
              attempts: 0,
              createdAt: clock.now(),
              claimDraftId: 'd_perm',
              payload: const {'draftId': 'd_perm'},
            ),
            dependsOnIds: const ['cmd_r1'],
          ),
        ]);

        // Simulate app killed while cmd_r1 was 'running'.
        await repo.claimReadyCommands(now: clock.now());

        final worker = OutboxWorker(
          repository: repo,
          transport: transport,
          connectivity: connectivity,
          clock: clock,
        );
        final report = await worker.drain();
        expect(report.succeededCount, 1);
        expect(report.failedCount, 1);
        expect(report.retriedCount, 0);

        final cmds = {for (final c in await repo.getAllCommands()) c.id: c};
        expect(cmds['cmd_r1']!.state, 'done');
        expect(cmds['cmd_perm']!.state, 'failed');
        expect(cmds['cmd_perm']!.attempts, 1);
        expect(cmds['cmd_perm']!.lastError, startsWith('validation_failed:'));
      },
    );

    test(
      'respects offline and Wi-Fi-only guard until unmetered network returns',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
        await _seedEvidenceAndDraft(
          db,
          draftId: 'd_wifi',
          evidenceIds: ['ev_w1'],
          now: clock.now(),
        );

        final repo = DriftOutboxRepository(db: db);
        final transport = _InstrumentedTransport();
        final connectivity = FakeConnectivityService(
          initialConnected: false,
          initialOnWifi: false,
        );

        await repo.enqueue([
          OutboxEnqueueRequest(
            command: UploadEvidenceCommand(
              id: 'cmd_w1',
              idempotencyKey: 'up_w1',
              attempts: 0,
              createdAt: clock.now(),
              evidenceId: 'ev_w1',
              uid: 'usr_1',
              claimDraftId: 'd_wifi',
            ),
          ),
        ]);

        final worker = OutboxWorker(
          repository: repo,
          transport: transport,
          connectivity: connectivity,
          clock: clock,
          isWifiOnlyEnabled: () => true,
        );

        final rOffline = await worker.drain();
        expect(rOffline.skippedOffline, isTrue);
        expect(rOffline.executedCount, 0);

        connectivity.setConnected(connected: true, onWifi: false);
        final rCellular = await worker.drain();
        expect(rCellular.skippedWifiOnly, isTrue);
        expect(rCellular.executedCount, 0);

        connectivity.setConnected(connected: true, onWifi: true);
        final rWifi = await worker.drain();
        expect(rWifi.succeededCount, 1);
      },
    );
  });
}
