import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/outbox/commands/submit_claim_command.dart';
import 'package:mobile/core/outbox/commands/upload_evidence_command.dart';
import 'package:mobile/core/outbox/drift_outbox_repository.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_providers.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';

final class _RecordingTransport implements CommandTransport {
  final List<String> uploadedEvidenceIds = [];
  final List<String> submitKeys = [];

  @override
  Future<Result<String>> uploadEvidence({
    required String evidenceId,
    required String uid,
  }) async {
    uploadedEvidenceIds.add(evidenceId);
    return Ok('staging/$uid/$evidenceId.webp');
  }

  @override
  Future<Result<SubmittedClaimReceipt>> submitClaim({
    required Map<String, dynamic> payload,
    required String idempotencyKey,
  }) async {
    submitKeys.add(idempotencyKey);
    return const Ok(
      SubmittedClaimReceipt(
        claimId: 'clm_resumed_1',
        claimNumber: 'ACC-2026-000077',
        status: 'submitted',
        submittedAtIso: '2026-06-15T16:00:00Z',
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

void main() {
  group('Mid-upload kill & resume (S6.9)', () {
    test(
      'resumes interrupted outbox without re-uploading completed photos',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final clock = TestClock(DateTime(2026, 6, 15, 16));
        final sec = clock.now().millisecondsSinceEpoch ~/ 1000;
        const draftId = 'draft_kill_resume';
        const reqId = '66666666-6666-4666-8666-666666666666';

        await db.into(db.claimDraftTable).insert(
              ClaimDraftTableCompanion.insert(
                id: draftId,
                ownerUid: 'usr_driver_01',
                schemaId: 'claim_default',
                schemaVersion: 1,
                status: const Value('queued'),
                clientRequestId: reqId,
                createdAt: sec,
                updatedAt: sec,
              ),
            );

        final evIds = ['ev_k1', 'ev_k2', 'ev_k3', 'ev_k4'];
        for (final id in evIds) {
          await db.into(db.evidenceTable).insert(
                EvidenceTableCompanion.insert(
                  id: id,
                  ownerUid: 'usr_driver_01',
                  type: 'scene',
                  webpPath: '/tmp/$id.webp',
                  thumbPath: '/tmp/${id}_thumb.webp',
                  sha256Original: 'a' * 64,
                  sha256Webp: 'b' * 64,
                  width: 1280,
                  height: 720,
                  sizeBytes: 85000,
                  capturedAt: sec,
                  createdAt: sec,
                ),
              );
        }

        // Session 1: enqueue 4 uploads + 1 dependent submit.
        final repo1 = DriftOutboxRepository(db: db);
        await repo1.enqueue([
          for (final id in evIds)
            OutboxEnqueueRequest(
              command: UploadEvidenceCommand(
                id: 'up_$id',
                idempotencyKey: 'key_$id',
                attempts: 0,
                createdAt: clock.now(),
                evidenceId: id,
                uid: 'usr_driver_01',
                claimDraftId: draftId,
              ),
            ),
          OutboxEnqueueRequest(
            command: SubmitClaimCommand(
              id: 'sub_$draftId',
              idempotencyKey: reqId,
              attempts: 0,
              createdAt: clock.now(),
              claimDraftId: draftId,
              payload: const {'draftId': draftId},
            ),
            dependsOnIds: [for (final id in evIds) 'up_$id'],
          ),
        ]);

        // Simulate 2 finished, 1 interrupted in 'running', 1 still 'pending'.
        await repo1.markDone('up_ev_k1');
        await repo1.markDone('up_ev_k2');
        await (db.update(db.outboxTable)
              ..where((t) => t.id.equals('up_ev_k3')))
            .write(const OutboxTableCompanion(state: Value('running')));

        // Session 2: fresh ProviderContainer + OutboxWorker after kill.
        final transport2 = _RecordingTransport();
        final container2 = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(const AppEnv('dev')),
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(clock),
            connectivityServiceProvider.overrideWithValue(
              FakeConnectivityService(),
            ),
            commandTransportProvider.overrideWithValue(transport2),
          ],
        );
        addTearDown(container2.dispose);

        final worker2 = container2.read(outboxWorkerProvider);
        final report = await worker2.drain();
        expect(report.succeededCount, 3); // ev_k3 + ev_k4 + submit
        expect(report.failedCount, 0);

        // Photos 1 & 2 NOT re-uploaded; only 3 & 4 ran, then SubmitClaim.
        expect(
          transport2.uploadedEvidenceIds,
          unorderedEquals(['ev_k3', 'ev_k4']),
        );
        expect(transport2.submitKeys, equals([reqId]));

        final draftRow = await (db.select(db.claimDraftTable)
              ..where((t) => t.id.equals(draftId)))
            .getSingle();
        expect(draftRow.status, 'sent');
        expect(draftRow.serverClaimId, 'clm_resumed_1');
      },
    );
  });
}
