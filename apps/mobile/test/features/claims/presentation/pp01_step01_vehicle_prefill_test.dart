import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/presentation/screens/pp01_claim_form_sheet.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/reference/data/repositories/fake_reference_repositories.dart';
import 'package:mobile/features/vehicles/data/repositories/drift_firestore_vehicles_repository.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PP-01 Step 1 Vehicle Selection & Prefill', () {
    testWidgets('Proto flavor: lists fake vehicles and prefills on selection',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('proto')),
          seedDataProvider.overrideWithValue(SeedData()),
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
            home: Pp01ClaimFormSheet(draftId: 'test_proto_draft'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1 title
      expect(find.text('Your vehicle'), findsOneWidget);

      // Verify fake vehicles from SeedData are rendered
      expect(find.text('Renault Clio (2021)'), findsOneWidget);
      expect(find.text('Peugeot 208 (2019)'), findsOneWidget);

      // Verify initial prefill: Renault Clio (veh_01) is primary in SeedData
      final initialAnswers = container
          .read(claimFormControllerProvider('test_proto_draft'))
          .workingDraft
          .answers;
      expect(initialAnswers['vehicle'], 'veh_01');
      expect(initialAnswers['insurer_name'], 'SAA Assurances');

      // Tap on second vehicle (Peugeot 208, veh_02)
      final peugeotCard = find.byKey(const ValueKey('vehicle_card_veh_02'));
      expect(peugeotCard, findsOneWidget);
      await tester.tap(peugeotCard);
      await tester.pumpAndSettle();

      // Verify answers updated to veh_02
      final updatedAnswers = container
          .read(claimFormControllerProvider('test_proto_draft'))
          .workingDraft
          .answers;
      expect(updatedAnswers['vehicle'], 'veh_02');
      expect(updatedAnswers['insurer_name'], 'CAAT Assurances');
      expect(updatedAnswers['policy_number'], 'POL-2023-1245');
      expect(
        updatedAnswers['certificate_valid_to'],
        isNotNull,
      );
    });

    testWidgets('Dev/Prod flavor: lists real Drift vehicles and prefills',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      // Seed insurer for foreign key
      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_atlas',
              name: 'Assurances Atlas',
              fetchedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
            ),
          );

      // Insert 2 real vehicles into Drift
      final now = DateTime.now();
      final expiry1 = now.add(const Duration(days: 180));
      final expiry2 = now.add(const Duration(days: 300));

      await db.into(db.vehicleTable).insert(
            VehicleTableCompanion.insert(
              id: 'veh_drift_01',
              ownerUid: 'usr_test_driver',
              plate: '11111 120 16',
              make: 'Toyota',
              model: 'Yaris',
              year: 2020,
              insurerId: 'ins_atlas',
              policyNumber: 'POL-ATLAS-111',
              policyExpiry: expiry1.millisecondsSinceEpoch ~/ 1000,
              isPrimary: const Value(1),
              verificationStatus: VehicleVerificationStatus.verified.name,
              updatedAt: now.millisecondsSinceEpoch ~/ 1000,
            ),
          );

      await db.into(db.vehicleTable).insert(
            VehicleTableCompanion.insert(
              id: 'veh_drift_02',
              ownerUid: 'usr_test_driver',
              plate: '22222 121 16',
              make: 'Hyundai',
              model: 'Tucson',
              year: 2022,
              insurerId: 'ins_atlas',
              policyNumber: 'POL-ATLAS-222',
              policyExpiry: expiry2.millisecondsSinceEpoch ~/ 1000,
              isPrimary: const Value(0),
              verificationStatus: VehicleVerificationStatus.verified.name,
              updatedAt: now.millisecondsSinceEpoch ~/ 1000,
            ),
          );

      final firestore = MockFirebaseFirestore();
      final functions = MockFirebaseFunctions();
      final auth = MockFirebaseAuth();
      final user = MockUser();
      when(() => user.uid).thenReturn('usr_test_driver');
      when(() => auth.currentUser).thenReturn(user);

      final connectivity = MockConnectivityService();
      when(() => connectivity.isConnected).thenReturn(false);

      final realDriftRepo = DriftFirestoreVehiclesRepository(
        db: db,
        firestore: firestore,
        functions: functions,
        auth: auth,
        connectivity: connectivity,
      );

      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('dev')),
          appDatabaseProvider.overrideWithValue(db),
          insurersRepositoryProvider.overrideWithValue(
            FakeInsurersRepository(),
          ),
          vehiclesRepositoryProvider.overrideWithValue(realDriftRepo),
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
            home: Pp01ClaimFormSheet(draftId: 'test_real_draft'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify real Drift vehicles are listed
      expect(find.text('Toyota Yaris (2020)'), findsOneWidget);
      expect(find.text('Hyundai Tucson (2022)'), findsOneWidget);

      // Initial prefill was the primary vehicle (Toyota Yaris)
      final answers = container
          .read(claimFormControllerProvider('test_real_draft'))
          .workingDraft
          .answers;
      expect(answers['vehicle'], 'veh_drift_01');
      expect(answers['insurer_name'], 'Assurances Atlas');
      expect(answers['policy_number'], 'POL-ATLAS-111');

      // Tap on second real vehicle (Hyundai Tucson)
      final tucsonCard = find.byKey(
        const ValueKey('vehicle_card_veh_drift_02'),
      );
      expect(tucsonCard, findsOneWidget);
      await tester.tap(tucsonCard);
      await tester.pumpAndSettle();

      // Verify answers updated to veh_drift_02
      final updatedAnswers = container
          .read(claimFormControllerProvider('test_real_draft'))
          .workingDraft
          .answers;
      expect(updatedAnswers['vehicle'], 'veh_drift_02');
      expect(updatedAnswers['insurer_name'], 'Assurances Atlas');
      expect(updatedAnswers['policy_number'], 'POL-ATLAS-222');
      expect(
        updatedAnswers['certificate_valid_to'],
        expiry2.toIso8601String().substring(0, 10),
      );
    });
  });
}
