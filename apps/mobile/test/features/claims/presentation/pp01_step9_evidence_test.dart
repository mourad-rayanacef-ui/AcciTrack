import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_form_schema_repository.dart';
import 'package:mobile/features/claims/presentation/screens/pp01_claim_form_sheet.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/reference/data/repositories/fake_reference_repositories.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';
import 'package:mobile/features/storage/data/repositories/fake_storage_repository.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PP-01 Step 9 Evidence Slots (Widget)', () {
    Widget buildWithRouter(ProviderContainer container, String draftId) {
      final router = GoRouter(
        initialLocation: '/form',
        routes: [
          GoRoute(
            path: '/form',
            builder: (_, __) => Pp01ClaimFormSheet(draftId: draftId),
          ),
          GoRoute(
            path: '/camera',
            builder: (context, state) {
              final type = state.uri.queryParameters['type'];
              return Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).pop(
                    type == 'plate' ? ['evi_plate_1'] : ['evi_front_1'],
                  ),
                  child: const Text('Return Camera Photo'),
                ),
              );
            },
          ),
          GoRoute(
            path: '/storage/pick',
            builder: (context, state) {
              final type = state.uri.queryParameters['type'];
              final ids = switch (type) {
                'scene' => ['evi_scene_1', 'evi_scene_2'],
                'damage' => ['evi_dmg_1', 'evi_dmg_2'],
                _ => ['evi_back_1'],
              };
              return Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).pop(ids),
                  child: const Text('Return Storage Pick'),
                ),
              );
            },
          ),
        ],
      );

      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          routerConfig: router,
        ),
      );
    }

    ProviderContainer createWidgetContainer(TestClock clock) {
      return ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('dev')),
          clockProvider.overrideWithValue(clock),
          storageRepositoryProvider.overrideWith(
            (ref) => FakeStorageRepository(
              ref.watch(seedDataProvider),
              clock: clock,
            ),
          ),
          claimDraftRepositoryProvider.overrideWith(
            (ref) => FakeClaimDraftRepository(clock: clock),
          ),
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
    }

    testWidgets(
      'Step 9 renders showInEvidenceStep slots, links via Camera & Storage, '
      'and keeps Next disabled until minimums are met',
      (tester) async {
        final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
        final container = createWidgetContainer(clock);
        addTearDown(container.dispose);

        const draftId = 'draft_step9_ui';
        await tester.pumpWidget(buildWithRouter(container, draftId));
        await tester.pumpAndSettle();

        final notifier =
            container.read(claimFormControllerProvider(draftId).notifier);
        await notifier.initFuture;
        notifier.goToStep(9);
        await tester.pumpAndSettle();

        // Plate and other-driver-papers (showInEvidenceStep) appear in Step 9.
        expect(
          find.byKey(const ValueKey('evidence_slot_plate_closeup')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('evidence_slot_other_driver_papers')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('pp01_step9_missing_hint')),
          findsOneWidget,
        );

        AppButton nextButton() => tester.widget<AppButton>(
              find.widgetWithText(AppButton, 'Next'),
            );
        expect(nextButton().onPressed, isNull);

        // Attach plate_closeup via Camera button.
        await tester.tap(
          find.byKey(const ValueKey('slot_camera_plate_closeup')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Return Camera Photo'));
        await tester.pumpAndSettle();

        // Attach scene_photos via My Storage button.
        await tester.drag(find.byType(ListView), const Offset(0, -150));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('slot_storage_scene_photos')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Return Storage Pick'));
        await tester.pumpAndSettle();

        // Verify storage links were created on the repository.
        final storageRepo = container.read(storageRepositoryProvider);
        final plateLinks = await storageRepo.getEvidenceLinks('evi_plate_1');
        expect(
          plateLinks.valueOrNull?.map((l) => (l.slotKey, l.draftId)),
          contains(('plate_closeup', draftId)),
        );
        final sceneLinks = await storageRepo.getEvidenceLinks('evi_scene_1');
        expect(
          sceneLinks.valueOrNull?.map((l) => (l.slotKey, l.draftId)),
          contains(('scene_photos', draftId)),
        );

        // Still missing damage_photos, constat_front, constat_back -> disabled.
        expect(nextButton().onPressed, isNull);

        // Fill remaining required slots.
        await notifier.addEvidence('damage_photos', 'evi_dmg_1');
        await notifier.addEvidence('damage_photos', 'evi_dmg_2');
        await notifier.addEvidence('constat_front', 'evi_front_1');
        await notifier.addEvidence('constat_back', 'evi_back_1');
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('pp01_step9_missing_hint')),
          findsNothing,
        );
        expect(nextButton().onPressed, isNotNull);

        await tester.tap(find.widgetWithText(AppButton, 'Next'));
        await tester.pumpAndSettle();
        expect(
          container.read(claimFormControllerProvider(draftId)).currentStep,
          10,
        );
      },
    );

    testWidgets('Step 9 hides other_driver_papers when hit-and-run is enabled',
        (tester) async {
      final clock = TestClock(DateTime(2026, 6, 15, 14, 30));
      final container = createWidgetContainer(clock);
      addTearDown(container.dispose);

      const draftId = 'draft_step9_hit_run';
      await tester.pumpWidget(buildWithRouter(container, draftId));
      await tester.pumpAndSettle();

      final notifier =
          container.read(claimFormControllerProvider(draftId).notifier);
      await notifier.initFuture;
      notifier.goToStep(4);
      notifier.setAnswer('no_other_vehicle', true);
      notifier.nextStep();
      notifier.goToStep(9);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('evidence_slot_plate_closeup')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('evidence_slot_other_driver_papers')),
        findsNothing,
      );
    });
  });

  group('PP-01 Step 9 Real Drift evidence_link persistence', () {
    late AppDatabase db;
    late TestClock clock;
    late DriftEvidenceRepository storageRepo;
    late DriftClaimDraftRepository draftRepo;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      clock = TestClock(DateTime(2026, 6, 15, 14, 30));
      storageRepo = DriftEvidenceRepository(
        db: db,
        ownerUid: 'drv_test',
        clock: clock,
      );
      draftRepo = DriftClaimDraftRepository(db: db, clock: clock);

      for (final (id, type) in [
        ('evi_plate_1', EvidenceType.plate),
        ('evi_scene_1', EvidenceType.scene),
      ]) {
        await storageRepo.addEvidenceItem(
          EvidenceItem(
            id: id,
            ownerUid: 'drv_test',
            type: type,
            webpPath: '/tmp/$id.webp',
            thumbPath: '/tmp/${id}_thumb.webp',
            sha256Original: 'a' * 64,
            sha256Webp: 'b' * 64,
            width: 1280,
            height: 720,
            sizeBytes: 120000,
            capturedAt: clock.now(),
            createdAt: clock.now(),
          ),
        );
      }
    });

    tearDown(() async {
      await db.close();
    });

    test('addEvidence & removeEvidence persist evidence_link rows in Drift',
        () async {
      const draftId = 'draft_step9_drift';
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('dev')),
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          storageRepositoryProvider.overrideWithValue(storageRepo),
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

      final notifier =
          container.read(claimFormControllerProvider(draftId).notifier);
      await notifier.initFuture;

      await notifier.addEvidence('plate_closeup', 'evi_plate_1');
      await notifier.addEvidence('scene_photos', 'evi_scene_1');

      final linksAfterAdd = await db.select(db.evidenceLinkTable).get();
      expect(
        linksAfterAdd.map((l) => (l.slotKey, l.evidenceId, l.draftId)),
        unorderedEquals([
          ('plate_closeup', 'evi_plate_1', draftId),
          ('scene_photos', 'evi_scene_1', draftId),
        ]),
      );

      await notifier.removeEvidence('scene_photos', 'evi_scene_1');
      final linksAfterRemove = await db.select(db.evidenceLinkTable).get();
      expect(
        linksAfterRemove.map((l) => (l.slotKey, l.evidenceId, l.draftId)),
        equals([('plate_closeup', 'evi_plate_1', draftId)]),
      );
    });
  });
}
