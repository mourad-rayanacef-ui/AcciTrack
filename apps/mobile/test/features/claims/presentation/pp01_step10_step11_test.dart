import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_form_schema_repository.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/validators/claim_form_validator.dart';
import 'package:mobile/features/claims/presentation/screens/pp01_claim_form_sheet.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/signature_pad.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/reference/data/repositories/fake_reference_repositories.dart';
import 'package:mobile/features/storage/data/repositories/fake_storage_repository.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PP-01 Step 10 & Step 11 (S6.2)', () {
    Widget buildSheet({
      required ProviderContainer container,
      required String draftId,
    }) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Pp01ClaimFormSheet(draftId: draftId),
        ),
      );
    }

    ProviderContainer createContainer({
      String flavor = 'dev',
      TestClock? clock,
      String? declarationText,
      ClaimDraft? seedDraft,
    }) {
      final clk = clock ?? TestClock(DateTime(2026, 6, 15, 14, 30));
      final draftRepo = FakeClaimDraftRepository(clock: clk);
      if (seedDraft != null) {
        draftRepo.saveDraft(seedDraft);
      }
      return ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(AppEnv(flavor)),
          clockProvider.overrideWithValue(clk),
          remoteConfigProvider.overrideWithValue(
            LocalRemoteConfigService(
              claimDeclarationText: declarationText ??
                  const LocalRemoteConfigService().claimDeclarationText,
            ),
          ),
          claimDraftRepositoryProvider.overrideWithValue(draftRepo),
          formSchemaRepositoryProvider.overrideWithValue(
            FakeFormSchemaRepository(),
          ),
          insurersRepositoryProvider.overrideWithValue(
            FakeInsurersRepository(),
          ),
          vehiclesRepositoryProvider.overrideWith(
            (ref) => FakeVehiclesRepository(ref.watch(seedDataProvider)),
          ),
          storageRepositoryProvider.overrideWith(
            (ref) => FakeStorageRepository(
              ref.watch(seedDataProvider),
              clock: clk,
            ),
          ),
        ],
      );
    }

    testWidgets(
      'Step 10 keeps notes verbatim, shows 800-char counter & reassurance card',
      (tester) async {
        final container = createContainer();
        addTearDown(container.dispose);

        const draftId = 'draft_step10';
        await tester.pumpWidget(
          buildSheet(container: container, draftId: draftId),
        );
        await tester.pumpAndSettle();

        final notifier =
            container.read(claimFormControllerProvider(draftId).notifier);
        await notifier.initFuture;
        notifier.goToStep(10);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('pp01_step10_reassurance')),
          findsOneWidget,
        );
        expect(find.text('0 / 800'), findsOneWidget);

        const verbatimNotes = '  Front bumper hit at 14:30.  \n';
        await tester.enterText(find.byType(TextField), verbatimNotes);
        await tester.pumpAndSettle();

        final savedNotes = container
            .read(claimFormControllerProvider(draftId))
            .workingDraft
            .answers['additional_notes'];
        expect(savedNotes, equals(verbatimNotes));
        expect(find.text('${verbatimNotes.length} / 800'), findsOneWidget);
      },
    );

    testWidgets(
      'Step 11 shows Edit links, deadline strip, Remote Config declaration, '
      'and SignaturePad inside RepaintBoundary',
      (tester) async {
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
        final seeded = ClaimDraft(
          id: 'draft_step11',
          driverUid: 'usr_driver_01',
          createdAt: clock.now(),
          updatedAt: clock.now(),
          currentStep: 11,
          answers: const {
            'vehicle': 'veh_01',
            'party_side': 'A',
            'accident_at': '2026-06-13 10:00',
            'accident_location': {
              'lat': 36.7538,
              'lng': 3.0588,
              'address': 'Alger Centre',
            },
          },
        );
        const customDecl = 'Custom Remote Config declaration placeholder.';
        final container = createContainer(
          clock: clock,
          declarationText: customDecl,
          seedDraft: seeded,
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          buildSheet(container: container, draftId: 'draft_step11'),
        );
        await tester.pumpAndSettle();

        final notifier = container
            .read(claimFormControllerProvider('draft_step11').notifier);
        await notifier.initFuture;
        notifier.goToStep(11);
        await tester.pumpAndSettle();

        // Deadline strip (5 days remaining) and Remote Config declaration.
        expect(
          find.byKey(const ValueKey('pp01_deadline_strip')),
          findsOneWidget,
        );
        expect(find.text(customDecl), findsOneWidget);

        // SignaturePad wrapped in RepaintBoundary.
        expect(
          find.ancestor(
            of: find.byKey(const ValueKey('signature_canvas')),
            matching: find.byType(RepaintBoundary),
          ),
          findsWidgets,
        );

        // Tap Edit on Step 3 -> navigates to Step 3.
        await tester.tap(find.byKey(const ValueKey('review_edit_step_3')));
        await tester.pumpAndSettle();
        expect(
          container
              .read(claimFormControllerProvider('draft_step11'))
              .currentStep,
          3,
        );
      },
    );

    testWidgets(
      'SignaturePad stores {v:1, w, h, strokes:[[[x,y]...]]}, clears, '
      'and enforces 20 KB limit',
      (tester) async {
        Map<String, dynamic>? latest;

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: SignaturePad(
                onChanged: (val) => latest = val,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final canvas = find.byKey(const ValueKey('signature_canvas'));
        await tester.drag(canvas, const Offset(60, 40));
        await tester.pumpAndSettle();

        expect(latest, isNotNull);
        expect(latest!['v'], 1);
        expect(latest!['w'], isA<int>());
        expect(latest!['h'], isA<int>());
        final strokes = latest!['strokes'] as List;
        expect(strokes, hasLength(1));
        expect((strokes.first as List).length, greaterThanOrEqualTo(2));
        expect(
          utf8.encode(jsonEncode(latest)).length,
          lessThanOrEqualTo(20480),
        );

        // Clear button resets strokes and emits null.
        await tester.tap(find.byKey(const ValueKey('signature_clear_button')));
        await tester.pumpAndSettle();
        expect(latest, isNull);
      },
    );

    test(
      'SignaturePad byte cap rejects payloads > 20 KB in validator',
      () async {
      final schema = await FakeFormSchemaRepository().getLatestSchema();
      final hugeStrokes = [
        [
          for (var i = 0; i < 3000; i++) [i.toDouble(), i.toDouble()],
        ],
      ];
      final payload = {
        'v': 1,
        'w': 320,
        'h': 180,
        'strokes': hugeStrokes,
      };
      final draft = ClaimDraft(
        id: 'd_sig_big',
        driverUid: 'usr_1',
        createdAt: DateTime(2026, 6, 15),
        updatedAt: DateTime(2026, 6, 15),
        declarationAccepted: true,
        signatureData: payload,
      );
      final errors = ClaimFormValidator.validateStep(
        11,
        schema.valueOrNull!.rawJson,
        draft,
      );
      expect(errors['signature'], 'Exceeds 20 KB size limit');
    });

    test('Send claim creates exactly one queued submission in Drift', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
      final draftRepo = DriftClaimDraftRepository(db: db, clock: clock);

      final complete = ClaimDraft(
        id: 'draft_send_one',
        driverUid: 'usr_driver_01',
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
          'insured_address': '12 Rue Didouche Mourad, Alger',
          'insured_phone': '0550123456',
          'insurer_name': 'SAA',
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
          'garage_place': 'Alger Centre',
          'inspection_place': 'Agence SAA Alger',
          'inspection_at': '2026-06-16 10:00',
          'inspection_phone': '0550123456',
          'vehicle_stolen': false,
          'vehicle_pledged': false,
          'heavy_vehicle': false,
          'towing_other': false,
          'additional_notes': '  Kept verbatim  ',
        },
        evidenceSlots: const {
          'plate_closeup': ['ev_p1'],
          'scene_photos': ['ev_s1', 'ev_s2'],
          'damage_photos': ['ev_d1', 'ev_d2'],
          'constat_front': ['ev_cf'],
          'constat_back': ['ev_cb'],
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
      await draftRepo.saveDraft(complete);

      final nowSec = clock.now().millisecondsSinceEpoch ~/ 1000;
      const slotTypes = {
        'plate_closeup': 'plate',
        'scene_photos': 'scene',
        'damage_photos': 'damage',
        'constat_front': 'constat',
        'constat_back': 'constat',
      };
      for (final entry in complete.evidenceSlots.entries) {
        final evType = slotTypes[entry.key] ?? 'scene';
        for (final evId in entry.value) {
          await db.into(db.evidenceTable).insert(
                EvidenceTableCompanion.insert(
                  id: evId,
                  ownerUid: 'usr_driver_01',
                  type: evType,
                  webpPath: '/tmp/$evId.webp',
                  thumbPath: '/tmp/${evId}_thumb.webp',
                  sha256Original: 'a' * 64,
                  sha256Webp: 'b' * 64,
                  width: 1600,
                  height: 1200,
                  sizeBytes: 120000,
                  capturedAt: nowSec,
                  createdAt: nowSec,
                ),
              );
          await db.into(db.evidenceLinkTable).insert(
                EvidenceLinkTableCompanion.insert(
                  id: 'lnk_$evId',
                  evidenceId: evId,
                  draftId: Value(complete.id),
                  slotKey: entry.key,
                  addedLater: const Value(0),
                  attachedAt: nowSec,
                ),
              );
        }
      }

      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('dev')),
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          connectivityServiceProvider.overrideWithValue(
            FakeConnectivityService(initialConnected: false),
          ),
          claimDraftRepositoryProvider.overrideWithValue(draftRepo),
          formSchemaRepositoryProvider.overrideWithValue(
            FakeFormSchemaRepository(),
          ),
          insurersRepositoryProvider.overrideWithValue(
            FakeInsurersRepository(),
          ),
          vehiclesRepositoryProvider.overrideWith(
            (ref) => FakeVehiclesRepository(ref.watch(seedDataProvider)),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(
        claimFormControllerProvider('draft_send_one').notifier,
      );
      await notifier.initFuture;

      // Double call to submitClaim creates only one queued draft.
      await Future.wait([
        notifier.submitClaim(),
        notifier.submitClaim(),
      ]);

      final afterState = container.read(
        claimFormControllerProvider('draft_send_one'),
      );
      expect(afterState.validationErrors, isEmpty);
      expect(afterState.submissionSuccess, isTrue);

      final rows = await db.select(db.claimDraftTable).get();
      expect(rows, hasLength(1));
      expect(rows.first.id, 'draft_send_one');
      expect(rows.first.status, 'queued');

      final hydrated =
          (await draftRepo.getDraftById('draft_send_one')).valueOrNull;
      expect(hydrated?.signatureData?['v'], 1);
      expect(hydrated?.answers['additional_notes'], '  Kept verbatim  ');
    });
  });
}
