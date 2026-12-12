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
import 'package:mobile/core/notifications/deadline_notification_service.dart';
import 'package:mobile/core/outbox/fake_command_transport.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/application/claim_submission_facade.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_form_schema_repository.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';

final class _CountingTransport implements CommandTransport {
  _CountingTransport(Clock clock)
      : _inner = FakeCommandTransport(clock: clock);

  int uploadCount = 0;
  int submitCount = 0;
  final FakeCommandTransport _inner;

  @override
  Future<Result<String>> uploadEvidence({
    required String evidenceId,
    required String uid,
  }) async {
    uploadCount += 1;
    return _inner.uploadEvidence(evidenceId: evidenceId, uid: uid);
  }

  @override
  Future<Result<SubmittedClaimReceipt>> submitClaim({
    required Map<String, dynamic> payload,
    required String idempotencyKey,
  }) async {
    submitCount += 1;
    return _inner.submitClaim(payload: payload, idempotencyKey: idempotencyKey);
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
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Journey J1 Mobile Outbox E2E (Offline -> Online Drain)', () {
    test(
      'queues complete draft offline, drains 7 photos + 1 submit on reconnect',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
        final sec = clock.now().millisecondsSinceEpoch ~/ 1000;

        final draftRepo = DriftClaimDraftRepository(db: db, clock: clock);
        final evRepo = DriftEvidenceRepository(
          db: db,
          ownerUid: 'usr_j1_driver',
          clock: clock,
        );
        final connectivity = FakeConnectivityService(initialConnected: false);
        final transport = _CountingTransport(clock);

        final draft = ClaimDraft(
          id: 'draft_j1_e2e',
          driverUid: 'usr_j1_driver',
          vehicleId: 'veh_01',
          clientRequestId: '77777777-7777-4777-8777-777777777777',
          createdAt: clock.now(),
          updatedAt: clock.now(),
          currentStep: 11,
          answers: const {
            'vehicle': 'veh_01',
            'party_side': 'A',
            'accident_at': '2026-06-15 13:00',
            'accident_location': {
              'lat': 36.7538,
              'lng': 3.0588,
              'address': 'Alger Centre',
            },
            'other_damage': false,
            'insured_name': 'Karim Benali',
            'insured_address': '12 Rue Didouche Mourad',
            'insured_phone': '0550123456',
            'insurer_name': 'Assurances Atlas',
            'policy_number': 'POL-2026-001',
            'certificate_valid_from': '2026-01-01',
            'certificate_valid_to': '2026-12-31',
            'driver_is_insured': true,
            'licence_number': 'LIC-16-998877',
            'licence_issued_on': '2020-05-10',
            'licence_issued_wilaya': '16',
            'licence_category': 'B',
            'driver_birth_date': '1992-03-14',
            'driver_habitual': true,
            'driver_lives_with_insured': true,
            'no_other_vehicle': true,
            'circumstances': ['1'],
            'vehicle_kind': 'car',
            'gendarmerie_report': false,
            'police_report': false,
            'injuries': false,
            'garage_place': 'Algiers',
            'inspection_place': 'Atlas Bab Ezzouar',
            'inspection_at': '2026-06-16 10:00',
            'inspection_phone': '0550123456',
            'vehicle_stolen': false,
            'vehicle_pledged': false,
            'heavy_vehicle': false,
            'towing_other': false,
          },
          evidenceSlots: const {
            'plate_closeup': ['88888888-8888-4888-8888-888888888801'],
            'scene_photos': [
              '88888888-8888-4888-8888-888888888802',
              '88888888-8888-4888-8888-888888888803',
            ],
            'damage_photos': [
              '88888888-8888-4888-8888-888888888804',
              '88888888-8888-4888-8888-888888888805',
            ],
            'constat_front': ['88888888-8888-4888-8888-888888888806'],
            'constat_back': ['88888888-8888-4888-8888-888888888807'],
          },
          declarationAccepted: true,
          signatureData: const {
            'v': 1,
            'w': 320,
            'h': 180,
            'strokes': [
              [
                [10.0, 20.0],
                [50.0, 40.0],
              ],
            ],
          },
        );
        await draftRepo.saveDraft(draft);

        for (final entry in draft.evidenceSlots.entries) {
          for (final id in entry.value) {
            await db.into(db.evidenceTable).insert(
                  EvidenceTableCompanion.insert(
                    id: id,
                    ownerUid: 'usr_j1_driver',
                    type: 'scene',
                    webpPath: '/tmp/$id.webp',
                    thumbPath: '/tmp/${id}_thumb.webp',
                    sha256Original: 'a' * 64,
                    sha256Webp: 'b' * 64,
                    width: 1600,
                    height: 1200,
                    sizeBytes: 90000,
                    capturedAt: sec,
                    createdAt: sec,
                  ),
                );
            await db.into(db.evidenceLinkTable).insert(
                  EvidenceLinkTableCompanion.insert(
                    id: 'lnk_$id',
                    evidenceId: id,
                    draftId: Value(draft.id),
                    slotKey: entry.key,
                    addedLater: const Value(0),
                    attachedAt: sec,
                  ),
                );
          }
        }

        final container = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(const AppEnv('dev')),
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(clock),
            connectivityServiceProvider.overrideWithValue(connectivity),
            commandTransportProvider.overrideWithValue(transport),
            claimDraftRepositoryProvider.overrideWithValue(draftRepo),
            storageRepositoryProvider.overrideWithValue(evRepo),
            deadlineNotificationServiceProvider.overrideWithValue(
              FakeDeadlineNotificationService(clock: clock),
            ),
          ],
        );
        addTearDown(container.dispose);

        final schema =
            (await FakeFormSchemaRepository().getLatestSchema()).valueOrNull!;
        final launchRes = await container
            .read(claimSubmissionFacadeProvider)
            .enqueueAndSubmit(
              draft: draft,
              schema: schema.rawJson,
              awaitDrain: true,
            );

        expect(launchRes.isOk, isTrue);
        expect(launchRes.valueOrNull!.isQueuedOffline, isTrue);
        expect(transport.uploadCount, 0);
        expect(transport.submitCount, 0);

        // Network returns -> outbox drains all 7 uploads then 1 SubmitClaim.
        connectivity.setConnected(connected: true);
        final report = await container.read(outboxWorkerProvider).drain();
        expect(report.succeededCount, 8);
        expect(transport.uploadCount, 7);
        expect(transport.submitCount, 1);

        final sent = (await draftRepo.getDraftById(draft.id)).valueOrNull!;
        expect(sent.status, 'sent');
        expect(sent.serverClaimId, isNotEmpty);
      },
    );
  });
}
