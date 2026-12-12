import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/claims/data/repositories/fake_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_claims_repository.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/vehicles/data/repositories/drift_firestore_vehicles_repository.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';
import 'package:mobile/features/vehicles/domain/repositories/vehicles_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

class _MockFunctions extends Mock implements FirebaseFunctions {}

class _MockAuth extends Mock implements FirebaseAuth {}

class _SlowVehiclesRepository implements VehiclesRepository {
  final _controller = StreamController<List<Vehicle>>.broadcast();

  @override
  Future<Result<void>> deleteVehicle(String id) async => const Ok(null);

  @override
  Future<Result<Vehicle?>> getPrimaryVehicle({String? ownerUid}) async =>
      const Ok(null);

  @override
  Future<Result<Vehicle>> getVehicleById(String id) async =>
      throw UnimplementedError();

  @override
  Future<Result<List<Vehicle>>> getVehicles({String? ownerUid}) {
    // Never completes to simulate a stalled storage/DB call.
    return Completer<Result<List<Vehicle>>>().future;
  }

  @override
  Future<Result<Vehicle>> saveVehicle(Vehicle vehicle) async => Ok(vehicle);

  @override
  Stream<List<Vehicle>> watchVehicles({String? ownerUid}) => _controller.stream;

  void emit(List<Vehicle> vehicles) => _controller.add(vehicles);

  void dispose() => _controller.close();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (_) async => null);
  });

  group('HomeSummaryProvider & Router stability (S3 Dashboard Fix)', () {
    test(
        'appRouterProvider keeps same GoRouter instance across session '
        'updates', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final routerBefore = container.read(appRouterProvider);
      container.read(sessionProvider.notifier).signInAsDriver();
      final routerAfter = container.read(appRouterProvider);

      expect(identical(routerBefore, routerAfter), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });

    test(
        'homeSummaryProvider updates reactively when vehicle stream emits '
        'even if one-shot getVehicles stalls', () async {
      final slowRepo = _SlowVehiclesRepository();
      addTearDown(slowRepo.dispose);

      final container = ProviderContainer(
        overrides: [
          vehiclesRepositoryProvider.overrideWithValue(slowRepo),
          claimDraftRepositoryProvider.overrideWith(
            (_) => FakeClaimDraftRepository(),
          ),
          claimsRepositoryProvider.overrideWith(
            (ref) => FakeClaimsRepository(ref.watch(seedDataProvider)),
          ),
          appEnvProvider.overrideWithValue(const AppEnv('dev')),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(homeSummaryProvider, (_, __) {});
      addTearDown(sub.close);

      final vehicle = Vehicle(
        id: 'veh_live_1',
        ownerUid: 'usr_driver_01',
        plate: '12345-116-16',
        make: 'Peugeot',
        model: '208',
        year: 2022,
        insurerId: 'ins_atlas',
        insurerName: 'Assurances Atlas',
        policyNumber: 'POL-123',
        policyExpiry: DateTime(2027, 6),
        verificationStatus: VehicleVerificationStatus.verified,
        isPrimary: true,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );
      slowRepo.emit([vehicle]);

      final summary = await container.read(homeSummaryProvider.future);
      expect(summary.primaryVehicle?.id, 'veh_live_1');
      expect(summary.primaryVehicle?.make, 'Peugeot');
    });

    test('DriftFirestoreVehiclesRepository.watchVehicles emits on local write',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final repo = DriftFirestoreVehiclesRepository(
        db: db,
        firestore: _MockFirestore(),
        functions: _MockFunctions(),
        auth: _MockAuth(),
      );

      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_atlas',
              name: 'Assurances Atlas',
              fetchedAt: 1000,
            ),
          );

      final stream = repo.watchVehicles(ownerUid: 'usr_1');
      final first = await stream.first;
      expect(first, isEmpty);

      final futureNext = stream.firstWhere((list) => list.isNotEmpty);
      await db.into(db.vehicleTable).insert(
            VehicleTableCompanion.insert(
              id: 'veh_db_1',
              ownerUid: 'usr_1',
              plate: '00123-116-16',
              make: 'Dacia',
              model: 'Sandero',
              year: 2021,
              insurerId: 'ins_atlas',
              policyNumber: 'POL-9',
              policyExpiry: 1900000000,
              verificationStatus: 'verified',
              updatedAt: 1000,
            ),
          );

      final updated = await futureNext;
      expect(updated, hasLength(1));
      expect(updated.first.id, 'veh_db_1');
      expect(updated.first.insurerName, 'Assurances Atlas');
    });
  });
}
