import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/presentation/screens/pp01_claim_form_sheet.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/reference/domain/entities/insurer.dart';
import 'package:mobile/features/reference/domain/repositories/reference_repositories.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

class _StubInsurersRepository implements InsurersRepository {
  static const _insurer = Insurer(
    id: 'ins_saa',
    name: 'SAA Assurances',
  );

  @override
  Future<Result<List<Insurer>>> getInsurers() async => const Ok([_insurer]);

  @override
  Future<Result<Insurer?>> getInsurerById(String id) async =>
      Ok(id == _insurer.id ? _insurer : null);
}

void main() {
  late AppDatabase db;
  late TestClock clock;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = TestClock(DateTime(2026, 6, 15, 14, 30));
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp({
    String flavor = 'dev',
    String? draftId,
    Locale locale = const Locale('en'),
  }) {
    return ProviderScope(
      overrides: [
        appEnvProvider.overrideWithValue(AppEnv(flavor)),
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        claimDraftRepositoryProvider.overrideWithValue(
          DriftClaimDraftRepository(db: db, clock: clock),
        ),
        vehiclesRepositoryProvider.overrideWith(
          (ref) => FakeVehiclesRepository(ref.watch(seedDataProvider)),
        ),
        insurersRepositoryProvider.overrideWithValue(_StubInsurersRepository()),
      ],
      child: MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Pp01ClaimFormSheet(draftId: draftId),
      ),
    );
  }

  testWidgets('shows skeleton while loading existing draft', (tester) async {
    await tester.pumpWidget(buildApp(draftId: 'loading_draft'));
    expect(find.byType(SkeletonBox), findsWidgets);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'Step 1 shows real vehicles, plate_closeup slot, and deadline strip',
    (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(
        find.text('Step 1 of 11 · Saved on this device'),
        findsOneWidget,
      );
      expect(find.text('Renault Clio (2021)'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('step_slot_plate_closeup')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('pp01_deadline_strip')),
        findsOneWidget,
      );
      expect(find.text('7 days left to declare'), findsOneWidget);
    },
  );

  testWidgets(
    'Step 3 blocks Next on visible required validation errors in dev',
    (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      final state =
          tester.state<ConsumerState>(find.byType(Pp01ClaimFormSheet));
      final notifier =
          state.ref.read(claimFormControllerProvider(null).notifier);
      notifier.goToStep(3);
      await tester.pumpAndSettle();

      expect(
        find.text('Step 3 of 11 · Saved on this device'),
        findsOneWidget,
      );

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Still on Step 3 because required fields are empty
      expect(
        find.text('Step 3 of 11 · Saved on this device'),
        findsOneWidget,
      );
      expect(find.text('Required'), findsWidgets);
    },
  );

  testWidgets(
    'Step 4 hit-and-run toggle hides other vehicle fields and advances',
    (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      final state =
          tester.state<ConsumerState>(find.byType(Pp01ClaimFormSheet));
      final notifier =
          state.ref.read(claimFormControllerProvider(null).notifier);
      notifier.goToStep(4);
      await tester.pumpAndSettle();

      expect(find.text('Make and type'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('step_slot_other_driver_papers')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.byKey(const ValueKey('step_slot_other_driver_papers')),
        findsOneWidget,
      );

      // Scroll back up to toggle "No other vehicle identified" switch ON
      await tester.scrollUntilVisible(
        find.byType(Switch),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.text('Make and type'), findsNothing);
      expect(
        find.byKey(const ValueKey('step_slot_other_driver_papers')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('pp01_hit_and_run_note')),
        findsOneWidget,
      );

      // Next advances cleanly to Step 5
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(
        find.text('Step 5 of 11 · Saved on this device'),
        findsOneWidget,
      );
    },
  );
}
