import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late TestClock clock;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = TestClock(DateTime(2026, 6, 15, 14, 30));
  });

  tearDown(() async {
    await db.close();
  });

  ProviderContainer createContainer() {
    return ProviderContainer(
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
      ],
    );
  }

  test(
    'Prototype clone isolates step edits: Back discards, Next commits',
    () async {
      final container = createContainer();
      addTearDown(container.dispose);
      final sub = container.listen(
        claimFormControllerProvider(null),
        (_, __) {},
      );
      addTearDown(sub.close);

      final notifier =
          container.read(claimFormControllerProvider(null).notifier);
      await notifier.initFuture;

      // Step 1 valid: select vehicle & party_side (prefilled), go to step 2
      notifier.nextStep();
      expect(container.read(claimFormControllerProvider(null)).currentStep, 2);

      // Edit exact_place on Step 2 workingDraft
      notifier.setAnswer('exact_place', 'Temporary aborted edit');
      expect(
        container
            .read(claimFormControllerProvider(null))
            .workingDraft
            .answers['exact_place'],
        equals('Temporary aborted edit'),
      );
      expect(
        container
            .read(claimFormControllerProvider(null))
            .committedDraft
            .answers
            .containsKey('exact_place'),
        isFalse,
      );

      // Back discards workingDraft without validation
      notifier.previousStep();
      final afterBack = container.read(claimFormControllerProvider(null));
      expect(afterBack.currentStep, 1);
      expect(
        afterBack.workingDraft.answers.containsKey('exact_place'),
        isFalse,
      );

      // Go forward again, enter valid edit, and commit via Next
      notifier.nextStep();
      notifier.setAnswer('exact_place', 'Confirmed street');
      notifier.nextStep();
      await notifier.saveIdle;

      final afterNext = container.read(claimFormControllerProvider(null));
      expect(afterNext.currentStep, 3);
      expect(
        afterNext.committedDraft.answers['exact_place'],
        equals('Confirmed street'),
      );

      final draftId = afterNext.committedDraft.id;
      final repo = container.read(claimDraftRepositoryProvider);
      final persisted =
          (await repo.getDraftById(draftId) as Ok<ClaimDraft?>).value;
      expect(persisted?.answers['exact_place'], equals('Confirmed street'));
      expect(persisted?.currentStep, equals(3));
    },
  );

  test('800 ms autosave and flushAutosave persist edits to Drift', () async {
    final container = createContainer();
    addTearDown(container.dispose);
    final sub = container.listen(
      claimFormControllerProvider(null),
      (_, __) {},
    );
    addTearDown(sub.close);

    final notifier =
        container.read(claimFormControllerProvider(null).notifier);
    await notifier.initFuture;

    notifier.setAnswer('exact_place', 'Autosaved place');

    // Before 800 ms, draft is not yet persisted via debounce
    final draftId =
        container.read(claimFormControllerProvider(null)).committedDraft.id;
    final repo = container.read(claimDraftRepositoryProvider);
    expect(
      (await repo.getDraftById(draftId) as Ok<ClaimDraft?>).value,
      isNull,
    );

    // Wait > 800 ms for autosave debounce
    await Future<void>.delayed(const Duration(milliseconds: 950));
    await notifier.saveIdle;
    final afterDebounce =
        (await repo.getDraftById(draftId) as Ok<ClaimDraft?>).value;
    expect(afterDebounce?.answers['exact_place'], equals('Autosaved place'));

    // Immediate pause flush saves without waiting 800 ms
    notifier.setAnswer('exact_place', 'Paused flush place');
    await notifier.flushAutosave();
    final afterFlush =
        (await repo.getDraftById(draftId) as Ok<ClaimDraft?>).value;
    expect(afterFlush?.answers['exact_place'], equals('Paused flush place'));
  });
}
