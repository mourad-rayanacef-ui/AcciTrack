import 'dart:async';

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
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/presentation/screens/dr05_claims_screen.dart';
import 'package:mobile/features/claims/presentation/screens/pp01_claim_form_sheet.dart';
import 'package:mobile/features/claims/presentation/widgets/pp02_save_exit_dialog.dart';
import 'package:mobile/features/home/presentation/screens/dr01_home_screen.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/reference/domain/entities/insurer.dart';
import 'package:mobile/features/reference/domain/repositories/reference_repositories.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

class _StubInsurersRepo implements InsurersRepository {
  @override
  Future<Result<List<Insurer>>> getInsurers() async => const Ok([
        Insurer(id: 'ins_saa', name: 'SAA Assurances'),
      ]);

  @override
  Future<Result<Insurer?>> getInsurerById(String id) async => const Ok(
        Insurer(id: 'ins_saa', name: 'SAA Assurances'),
      );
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

  Widget buildRouterApp({
    required String initialLocation,
    Locale locale = const Locale('en'),
  }) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, __) => const Dr01HomeScreen(),
        ),
        GoRoute(
          path: '/claims',
          builder: (_, __) => const Dr05ClaimsScreen(),
        ),
        GoRoute(
          path: '/claims/new',
          builder: (_, __) => const Pp01ClaimFormSheet(),
        ),
        GoRoute(
          path: '/claims/draft/:draftId',
          builder: (_, state) => Pp01ClaimFormSheet(
            draftId: state.pathParameters['draftId'],
          ),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        appEnvProvider.overrideWithValue(const AppEnv('dev')),
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        claimDraftRepositoryProvider.overrideWithValue(
          DriftClaimDraftRepository(db: db, clock: clock),
        ),
        vehiclesRepositoryProvider.overrideWith(
          (ref) => FakeVehiclesRepository(ref.watch(seedDataProvider)),
        ),
        insurersRepositoryProvider.overrideWithValue(_StubInsurersRepo()),
      ],
      child: MaterialApp.router(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    );
  }

  testWidgets('PP-02 dialog renders localized strings and returns actions', (
    tester,
  ) async {
    Pp02Action? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await Pp02SaveExitDialog.show(context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Leave the claim form?'), findsOneWidget);
    expect(find.byKey(const ValueKey('pp02_save_exit_btn')), findsOneWidget);
    expect(find.byKey(const ValueKey('pp02_keep_filling_btn')), findsOneWidget);
    expect(find.byKey(const ValueKey('pp02_discard_btn')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pp02_save_exit_btn')));
    await tester.pumpAndSettle();
    expect(result, Pp02Action.saveAndExit);
  });

  testWidgets(
    'Save & exit persists draft, shows in DR-05 & DR-01, resumes & discards',
    (tester) async {
      await tester.pumpWidget(buildRouterApp(initialLocation: '/home'));
      await tester.pumpAndSettle();

      // Open /claims/new from GoRouter context inside Home
      final homeCtx = tester.element(find.byType(Dr01HomeScreen));
      unawaited(GoRouter.of(homeCtx).push('/claims/new'));
      await tester.pumpAndSettle();

      // Advance to Step 2 and enter a field
      final formState =
          tester.state<ConsumerState>(find.byType(Pp01ClaimFormSheet));
      final notifier = formState.ref.read(
        claimFormControllerProvider(null).notifier,
      );
      notifier.goToStep(2);
      notifier.setAnswer('exact_place', 'Rue Didouche Mourad');
      await tester.pumpAndSettle();

      // Tap close -> PP-02 -> Save and exit
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pp02_save_exit_btn')));
      await tester.pumpAndSettle();

      // Back on DR-01 Home: real draft card should show Step 2 of 11 & time
      expect(
        find.byKey(const ValueKey('dr01_resume_draft_card')),
        findsOneWidget,
      );
      expect(find.text('Step 2 of 11'), findsOneWidget);
      expect(find.text('Saved on this device at 14:30'), findsOneWidget);
      expect(find.text('7 days left to declare'), findsOneWidget);

      // Navigate to DR-05 My claims and verify saved draft card renders
      final ctxAfterExit = tester.element(find.byType(Dr01HomeScreen));
      unawaited(GoRouter.of(ctxAfterExit).push('/claims'));
      await tester.pumpAndSettle();

      expect(find.text('Saved drafts'), findsOneWidget);
      expect(find.text('Step 2 of 11'), findsOneWidget);
      expect(find.text('Continue draft'), findsOneWidget);

      // Tap Continue draft -> opens PP-01 at Step 2 with preserved answer
      await tester.tap(find.text('Continue draft'));
      await tester.pumpAndSettle();

      expect(
        find.text('Step 2 of 11 · Saved on this device'),
        findsOneWidget,
      );
      expect(find.text('Rue Didouche Mourad'), findsOneWidget);

      // Tap close -> PP-02 -> Discard this draft
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pp02_discard_btn')));
      await tester.pumpAndSettle();

      // Draft was deleted from DR-05
      final draftsAfter = await DriftClaimDraftRepository(db: db, clock: clock)
          .getDrafts(ownerUid: 'usr_driver_01');
      expect(draftsAfter.valueOrNull, isEmpty);

      // Flush Drift StreamQueryStore.markAsClosed 0ms timer before teardown.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );
}
