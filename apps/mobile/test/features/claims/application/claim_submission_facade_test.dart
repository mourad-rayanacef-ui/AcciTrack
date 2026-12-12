import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/notifications/deadline_notification_service.dart';
import 'package:mobile/core/outbox/fake_command_transport.dart';
import 'package:mobile/core/outbox/fake_outbox_repository.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_providers.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/application/claim_submission_facade.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_form_schema_repository.dart';
import 'package:mobile/features/claims/data/repositories/hybrid_claims_repository.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/presentation/widgets/pp05_send_result_dialog.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';

ClaimDraft _completeDraft(DateTime now) {
  return ClaimDraft(
    id: 'draft_facade_1',
    driverUid: 'usr_driver_01',
    vehicleId: 'veh_01',
    clientRequestId: '11111111-1111-4111-8111-111111111111',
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
      'additional_notes': 'Front impact only.',
    },
    evidenceSlots: const {
      'plate_closeup': ['22222222-2222-4222-8222-222222222201'],
      'scene_photos': [
        '22222222-2222-4222-8222-222222222202',
        '22222222-2222-4222-8222-222222222203',
      ],
      'damage_photos': [
        '22222222-2222-4222-8222-222222222204',
        '22222222-2222-4222-8222-222222222205',
      ],
      'constat_front': ['22222222-2222-4222-8222-222222222206'],
      'constat_back': ['22222222-2222-4222-8222-222222222207'],
    },
    declarationAccepted: true,
    signatureData: const {
      'v': 1,
      'w': 320,
      'h': 180,
      'strokes': [
        [
          [10.0, 20.0],
          [60.0, 40.0],
        ],
      ],
    },
  );
}

void main() {
  group('ClaimSubmissionFacade & PP-05 (S6.8)', () {
    test(
      'freezes draft, enqueues uploads + submit, drains, and saves receipt',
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
        final fakeNotifs = FakeDeadlineNotificationService(clock: clock);
        await fakeNotifs.scheduleForTarget(
          targetId: 'draft:draft_facade_1',
          deadlineAt: clock.now().add(const Duration(days: 5)),
          deepLinkRoute: '/claims/draft/draft_facade_1',
        );

        final draft = _completeDraft(clock.now());
        await draftRepo.saveDraft(draft);

        final sec = clock.now().millisecondsSinceEpoch ~/ 1000;
        const slotTypes = {
          'plate_closeup': 'plate',
          'scene_photos': 'scene',
          'damage_photos': 'damage',
          'constat_front': 'constat',
          'constat_back': 'constat',
        };
        for (final entry in draft.evidenceSlots.entries) {
          for (final id in entry.value) {
            await db.into(db.evidenceTable).insert(
                  EvidenceTableCompanion.insert(
                    id: id,
                    ownerUid: 'usr_driver_01',
                    type: slotTypes[entry.key] ?? 'scene',
                    webpPath: '/tmp/$id.webp',
                    thumbPath: '/tmp/${id}_thumb.webp',
                    sha256Original: 'a' * 64,
                    sha256Webp: 'b' * 64,
                    width: 1600,
                    height: 1200,
                    sizeBytes: 95000,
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
        final kvCache = DriftKvCacheStore(db, clock: clock);
        final hybridRepo = HybridClaimsRepository(
          db: db,
          kvCache: kvCache,
          ownerUid: 'usr_driver_01',
          clock: clock,
        );

        final container = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(const AppEnv('dev')),
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(clock),
            connectivityServiceProvider.overrideWithValue(
              FakeConnectivityService(),
            ),
            commandTransportProvider.overrideWithValue(
              FakeCommandTransport(clock: clock),
            ),
            claimDraftRepositoryProvider.overrideWithValue(draftRepo),
            storageRepositoryProvider.overrideWithValue(evRepo),
            deadlineNotificationServiceProvider.overrideWithValue(fakeNotifs),
            claimsRepositoryProvider.overrideWithValue(hybridRepo),
          ],
        );
        addTearDown(container.dispose);

        final facade = container.read(claimSubmissionFacadeProvider);
        final result = await facade.enqueueAndSubmit(
          draft: draft,
          schema: schema.rawJson,
          awaitDrain: true,
        );

        expect(result.isOk, isTrue);
        final launch = result.valueOrNull!;
        expect(launch.isSent, isTrue);
        expect(launch.claimNumber, 'ACC-2026-000001');

        // Draft deadline reminders cancelled upon queueing.
        expect(fakeNotifs.cancelledTargets, contains('draft:draft_facade_1'));

        // All 7 uploads + 1 submit are done.
        final outboxRows =
            await container.read(outboxRepositoryProvider).getAllCommands();
        expect(outboxRows, hasLength(8));
        expect(outboxRows.every((r) => r.state == 'done'), isTrue);

        // Claim appears immediately in HybridClaimsRepository offline cache.
        final claimsList = (await hybridRepo.getClaims()).valueOrNull!;
        expect(claimsList, hasLength(1));
        expect(claimsList.first.claimNumber, 'ACC-2026-000001');
      },
    );

    testWidgets(
      'PP-05 displays live photo upload progress and sent claim number',
      (tester) async {
        final fakeOutbox = FakeOutboxRepository();
        addTearDown(fakeOutbox.dispose);
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));

        await fakeOutbox.enqueue([
          for (var i = 1; i <= 3; i++)
            OutboxEnqueueRequest(
              command: _FakeUploadStub(
                id: 'up_$i',
                draftId: 'd_live',
                createdAt: clock.now(),
              ),
            ),
          OutboxEnqueueRequest(
            command: _FakeSubmitStub(
              id: 'sub_live',
              draftId: 'd_live',
              createdAt: clock.now(),
            ),
          ),
        ]);
        await fakeOutbox.markDone('up_1');

        final fakeDraftRepo = FakeClaimDraftRepository(clock: clock);
        addTearDown(fakeDraftRepo.dispose);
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
              home: Scaffold(
                body: Pp05SendResultDialog(
                  claimNumber: 'ACC-2026-000001',
                  draftId: 'd_live',
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('1 of 3 photos uploaded'), findsOneWidget);

        // Complete remaining uploads + submit -> transitions to Sent.
        await fakeOutbox.markDone('up_2');
        await fakeOutbox.markDone('up_3');
        await fakeOutbox.markDone('sub_live');
        container.read(submissionReceiptsProvider.notifier).state = {
          'd_live': const SubmittedClaimReceipt(
            claimId: 'clm_live',
            claimNumber: 'ACC-2026-000009',
            status: 'submitted',
            submittedAtIso: '2026-06-15T14:30:00Z',
            deadlineDays: 7,
          ),
        };
        await tester.pumpAndSettle();

        expect(find.text('Claim submitted!'), findsOneWidget);
        expect(find.textContaining('ACC-2026-000009'), findsOneWidget);
      },
    );
  });
}

class _FakeUploadStub extends OutboxCommand {
  const _FakeUploadStub({
    required super.id,
    required String draftId,
    required super.createdAt,
  })  : _draftId = draftId,
        super(idempotencyKey: id, attempts: 0);

  final String _draftId;

  @override
  String? get draftId => _draftId;

  @override
  String get type => OutboxCommand.typeUploadEvidence;

  @override
  Map<String, dynamic> toPayload() => {
        'evidenceId': id,
        'uid': 'usr_1',
        'draftId': _draftId,
      };

  @override
  Future<Result<void>> execute(
    CommandTransport transport,
    OutboxSideEffects effects,
  ) =>
      throw UnimplementedError();
}

class _FakeSubmitStub extends OutboxCommand {
  const _FakeSubmitStub({
    required super.id,
    required String draftId,
    required super.createdAt,
  })  : _draftId = draftId,
        super(idempotencyKey: id, attempts: 0);

  final String _draftId;

  @override
  String? get draftId => _draftId;

  @override
  String get type => OutboxCommand.typeSubmitClaim;

  @override
  Map<String, dynamic> toPayload() => {'draftId': _draftId};

  @override
  Future<Result<void>> execute(
    CommandTransport transport,
    OutboxSideEffects effects,
  ) =>
      throw UnimplementedError();
}
