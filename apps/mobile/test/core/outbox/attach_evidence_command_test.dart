import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/outbox/commands/attach_evidence_command.dart';
import 'package:mobile/core/outbox/commands/upload_evidence_command.dart';
import 'package:mobile/core/outbox/fake_outbox_repository.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/core/outbox/outbox_worker.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';

class _RecordingAttachTransport implements CommandTransport {
  _RecordingAttachTransport({this.attachFailure});

  final Failure? attachFailure;
  final List<String> calls = [];

  @override
  Future<Result<String>> uploadEvidence({
    required String evidenceId,
    required String uid,
  }) async {
    calls.add('upload:$evidenceId');
    return Ok('staging/$uid/$evidenceId.webp');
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
  }) async {
    calls.add('attach:$claimId:${evidenceIds.join(',')}');
    if (attachFailure != null) return Err(attachFailure!);
    return const Ok(null);
  }

  @override
  Future<Result<SubmittedClaimReceipt>> submitClaim({
    required Map<String, dynamic> payload,
    required String idempotencyKey,
  }) async =>
      const Err(UnknownFailure());
}

void main() {
  group('AttachEvidenceCommand & Outbox dependency (S7.3)', () {
    test('runs only after UploadEvidenceCommand dependency finishes', () async {
      final repo = FakeOutboxRepository();
      addTearDown(repo.dispose);
      final transport = _RecordingAttachTransport();
      final attachedEvents = <(String, List<String>)>[];
      final now = DateTime.utc(2026, 12, 6, 12);

      await repo.enqueue([
        OutboxEnqueueRequest(
          command: UploadEvidenceCommand(
            id: 'up_1',
            idempotencyKey: 'k_up_1',
            attempts: 0,
            createdAt: now,
            evidenceId: 'evi_1',
            uid: 'drv_1',
          ),
        ),
        OutboxEnqueueRequest(
          command: AttachEvidenceCommand(
            id: 'att_1',
            idempotencyKey: 'k_att_1',
            attempts: 0,
            createdAt: now,
            claimId: 'clm_1',
            uid: 'drv_1',
            evidenceIds: const ['evi_1'],
            notes: 'Garage receipt',
          ),
          dependsOnIds: const ['up_1'],
        ),
      ]);

      final worker = OutboxWorker(
        repository: repo,
        transport: transport,
        connectivity: FakeConnectivityService(),
        clock: TestClock(now),
        onEvidenceAttached: ({
          required String claimId,
          required List<String> evidenceIds,
        }) async {
          attachedEvents.add((claimId, evidenceIds));
        },
      );

      final report = await worker.drain();
      expect(report.succeededCount, 2);
      expect(transport.calls, ['upload:evi_1', 'attach:clm_1:evi_1']);
      expect(attachedEvents.length, 1);
      expect(attachedEvents.first.$1, 'clm_1');
      expect(attachedEvents.first.$2, ['evi_1']);
    });

    test('triggers onAttachRejected when server permanently rejects attach',
        () async {
      final repo = FakeOutboxRepository();
      addTearDown(repo.dispose);
      final transport = _RecordingAttachTransport(
        attachFailure: const ClaimClosedFailure(),
      );
      final rejected = <(String, List<String>, Failure)>[];
      final now = DateTime.utc(2026, 12, 6, 12);

      await repo.enqueue([
        OutboxEnqueueRequest(
          command: AttachEvidenceCommand(
            id: 'att_2',
            idempotencyKey: 'k_att_2',
            attempts: 0,
            createdAt: now,
            claimId: 'clm_closed',
            uid: 'drv_1',
            evidenceIds: const ['evi_2'],
          ),
        ),
      ]);

      final worker = OutboxWorker(
        repository: repo,
        transport: transport,
        connectivity: FakeConnectivityService(),
        clock: TestClock(now),
        onAttachRejected: ({
          required String claimId,
          required List<String> evidenceIds,
          required Failure failure,
        }) async {
          rejected.add((claimId, evidenceIds, failure));
        },
      );

      final report = await worker.drain();
      expect(report.failedCount, 1);
      expect(rejected.length, 1);
      expect(rejected.first.$1, 'clm_closed');
      expect(rejected.first.$2, ['evi_2']);
      expect(rejected.first.$3, isA<ClaimClosedFailure>());
    });
  });
}
