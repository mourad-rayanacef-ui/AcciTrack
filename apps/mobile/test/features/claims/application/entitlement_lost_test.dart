import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/notifications/deadline_notification_service.dart';
import 'package:mobile/core/outbox/commands/submit_claim_command.dart';
import 'package:mobile/core/outbox/fake_outbox_repository.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_providers.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/application/claim_submission_facade.dart';
import 'package:mobile/features/claims/application/submission_progress_provider.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_claims_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_form_schema_repository.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/presentation/screens/dr05_claims_screen.dart';
import 'package:mobile/features/reference/application/reference_providers.dart'
    hide kvCacheStoreProvider;
import 'package:mobile/features/reference/data/repositories/fake_reference_repositories.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

final class _ToggleEntitlementTransport implements CommandTransport {
  bool entitled = false;
  int uploadCalls = 0;
  int submitCalls = 0;

  @override
  Future<Result<String>> uploadEvidence({
    required String evidenceId,
    required String uid,
  }) async {
    uploadCalls += 1;
    return Ok('staging/$uid/$evidenceId.webp');
  }

  @override
  Future<Result<SubmittedClaimReceipt>> submitClaim({
    required Map<String, dynamic> payload,
    required String idempotencyKey,
  }) async {
    submitCalls += 1;
    if (!entitled) {
      return const Err<SubmittedClaimReceipt>(EntitlementFailure('claims'));
    }
    return const Ok(
      SubmittedClaimReceipt(
        claimId: 'clm_entitled_1',
        claimNumber: 'ACC-2026-000042',
        status: 'submitted',
        submittedAtIso: '2026-06-15T15:00:00Z',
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

ClaimDraft _seedCompleteDraft(DateTime now) => ClaimDraft(
      id: 'draft_ent_lost',
      driverUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      clientRequestId: '33333333-3333-4333-8333-333333333333',
      createdAt: now,
      updatedAt: now,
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
        'plate_closeup': ['44444444-4444-4444-8444-444444444401'],
        'scene_photos': [
          '44444444-4444-4444-8444-444444444402',
          '44444444-4444-4444-8444-444444444403',
        ],
        'damage_photos': [
          '44444444-4444-4444-8444-444444444404',
          '44444444-4444-4444-8444-444444444405',
        ],
        'constat_front': ['44444444-4444-4444-8444-444444444406'],
        'constat_back': ['44444444-4444-4444-8444-444444444407'],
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

void main() {
  group('Entitlement lost mid-send (S6.9)', () {
    test(
      'preserves queued draft, evidence, and outbox; Retry succeeds later '
      'without re-uploading finished photos',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
        final draftRepo = DriftClaimDraftRepository(db: db, clock: clock);
        final evRepo = DriftEvidenceRepository(
          db: db,
          ownerUid: 'usr_driver_01',
          clock: clock,
        );
        final draft = _seedCompleteDraft(clock.now());
        await draftRepo.saveDraft(draft);

        final sec = clock.now().millisecondsSinceEpoch ~/ 1000;
        for (final entry in draft.evidenceSlots.entries) {
          for (final id in entry.value) {
            await db.into(db.evidenceTable).insert(
                  EvidenceTableCompanion.insert(
                    id: id,
                    ownerUid: 'usr_driver_01',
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

        final schema =
            (await FakeFormSchemaRepository().getLatestSchema()).valueOrNull!;
        final transport = _ToggleEntitlementTransport()..entitled = false;

        final container = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(const AppEnv('dev')),
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(clock),
            connectivityServiceProvider.overrideWithValue(
              FakeConnectivityService(),
            ),
            commandTransportProvider.overrideWithValue(transport),
            claimDraftRepositoryProvider.overrideWithValue(draftRepo),
            storageRepositoryProvider.overrideWithValue(evRepo),
            deadlineNotificationServiceProvider.overrideWithValue(
              FakeDeadlineNotificationService(clock: clock),
            ),
          ],
        );
        addTearDown(container.dispose);

        final facade = container.read(claimSubmissionFacadeProvider);
        final first = await facade.enqueueAndSubmit(
          draft: draft,
          schema: schema.rawJson,
          awaitDrain: true,
        );
        expect(first.isOk, isTrue);
        expect(transport.uploadCalls, 7);
        expect(transport.submitCalls, 1);

        // Draft and all 7 evidence/link rows remain intact!
        final persisted =
            (await draftRepo.getDraftById(draft.id)).valueOrNull!;
        expect(persisted.status, 'queued');
        expect(await db.select(db.evidenceTable).get(), hasLength(7));
        expect(await db.select(db.evidenceLinkTable).get(), hasLength(7));

        final progressSub = container.listen(
          submissionProgressProvider(draft.id),
          (_, __) {},
        );
        addTearDown(progressSub.close);
        final progress = await container.read(
          submissionProgressProvider(draft.id).future,
        );
        expect(progress.status, SubmissionStatus.entitlementBlocked);
        expect(progress.uploadedCount, 7);

        // Entitlement restored -> Retry sends SubmitClaim only (no re-upload).
        transport.entitled = true;
        await facade.retrySubmission(draft.id);

        expect(transport.uploadCalls, 7);
        expect(transport.submitCalls, 2);

        final sentDraft =
            (await draftRepo.getDraftById(draft.id)).valueOrNull!;
        expect(sentDraft.status, 'sent');
        expect(sentDraft.serverClaimId, 'clm_entitled_1');
      },
    );

    testWidgets(
      'DR-05 displays entitlement-blocked banner and Retry button',
      (tester) async {
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
        final fakeDraftRepo = FakeClaimDraftRepository(
          clock: clock,
          initialDrafts: [
            ClaimDraft(
              id: 'draft_ui_ent',
              driverUid: 'usr_driver_01',
              status: 'queued',
              clientRequestId: '55555555-5555-4555-8555-555555555555',
              createdAt: clock.now(),
              updatedAt: clock.now(),
            ),
          ],
        );
        addTearDown(fakeDraftRepo.dispose);

        final fakeOutbox = FakeOutboxRepository();
        addTearDown(fakeOutbox.dispose);
        await fakeOutbox.enqueue([
          OutboxEnqueueRequest(
            command: SubmitClaimCommand(
              id: 'sub_draft_ui_ent',
              idempotencyKey: '55555555-5555-4555-8555-555555555555',
              attempts: 0,
              createdAt: clock.now(),
              claimDraftId: 'draft_ui_ent',
              payload: const {'draftId': 'draft_ui_ent'},
            ),
          ),
        ]);
        await fakeOutbox.markFailed(
          'sub_draft_ui_ent',
          attempts: 1,
          lastError: 'entitlement_required:claims',
        );

        final transport = _ToggleEntitlementTransport()..entitled = true;
        final container = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(const AppEnv('dev')),
            clockProvider.overrideWithValue(clock),
            kvCacheStoreProvider.overrideWithValue(null),
            claimDraftRepositoryProvider.overrideWithValue(fakeDraftRepo),
            outboxRepositoryProvider.overrideWithValue(fakeOutbox),
            connectivityServiceProvider.overrideWithValue(
              FakeConnectivityService(),
            ),
            commandTransportProvider.overrideWithValue(transport),
            claimsRepositoryProvider.overrideWith(
              (ref) => FakeClaimsRepository(ref.watch(seedDataProvider)),
            ),
            vehiclesRepositoryProvider.overrideWith(
              (ref) => FakeVehiclesRepository(ref.watch(seedDataProvider)),
            ),
            insurersRepositoryProvider.overrideWithValue(
              FakeInsurersRepository(),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('en'),
              home: Dr05ClaimsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('dr05_queued_draft_ui_ent')),
          findsOneWidget,
        );
        expect(find.text('Subscription required to submit'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('dr05_retry_draft_ui_ent')),
          findsOneWidget,
        );
      },
    );
  });
}
