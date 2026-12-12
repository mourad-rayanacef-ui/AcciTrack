import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/features/vehicles/data/repositories/drift_firestore_vehicles_repository.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

// ignore: subtype_of_sealed_class
class MockCollectionReference extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockDocumentReference extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

class MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

class MockHttpsCallable extends Mock implements HttpsCallable {}

class MockHttpsCallableResult extends Mock
    implements HttpsCallableResult<dynamic> {}

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  late AppDatabase db;
  late MockFirebaseFirestore firestore;
  late MockCollectionReference vehiclesCollection;
  late MockDocumentReference vehicleDoc;
  late MockFirebaseFunctions functions;
  late MockHttpsCallable callable;
  late MockFirebaseAuth auth;
  late MockUser user;
  late MockConnectivityService connectivity;
  late DriftFirestoreVehiclesRepository repository;

  final testVehicle = Vehicle(
    id: 'veh_01',
    ownerUid: 'usr_test_01',
    plate: '12345 116 16',
    make: 'Renault',
    model: 'Clio 4',
    year: 2016,
    insurerId: 'ins_atlas',
    insurerName: 'Assurances Atlas',
    policyNumber: 'POL-123456',
    policyExpiry: DateTime(2027, 6),
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    isPrimary: true,
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    firestore = MockFirebaseFirestore();
    vehiclesCollection = MockCollectionReference();
    vehicleDoc = MockDocumentReference();
    functions = MockFirebaseFunctions();
    callable = MockHttpsCallable();
    auth = MockFirebaseAuth();
    user = MockUser();
    connectivity = MockConnectivityService();

    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn('usr_test_01');

    when(() => firestore.collection('vehicles')).thenReturn(vehiclesCollection);
    when(() => vehiclesCollection.doc(any())).thenReturn(vehicleDoc);
    when(() => vehicleDoc.set(any(), any())).thenAnswer((_) async {});
    when(() => vehicleDoc.delete()).thenAnswer((_) async {});

    when(() => connectivity.isConnected).thenReturn(true);

    when(() => functions.httpsCallable('deleteVehicle')).thenReturn(callable);
    when(() => callable.call<dynamic>(any<dynamic>()))
        .thenAnswer((_) async => MockHttpsCallableResult());

    repository = DriftFirestoreVehiclesRepository(
      db: db,
      firestore: firestore,
      functions: functions,
      auth: auth,
      connectivity: connectivity,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftFirestoreVehiclesRepository', () {
    test('getVehicles returns empty list when no vehicles stored', () async {
      final result = await repository.getVehicles(ownerUid: 'usr_test_01');
      expect(result.isOk, isTrue);
      expect(result.valueOrNull, isEmpty);
    });

    test('saveVehicle writes to Drift and reads it back normalized', () async {
      // First insert the referenced insurer into Drift to satisfy foreign key
      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_atlas',
              name: 'Assurances Atlas',
              fetchedAt: 1700000000,
            ),
          );

      final saveResult = await repository.saveVehicle(testVehicle);
      expect(saveResult.isOk, isTrue);

      final listResult = await repository.getVehicles(ownerUid: 'usr_test_01');
      expect(listResult.isOk, isTrue);
      final list = listResult.valueOrNull!;
      expect(list.length, equals(1));
      expect(list.first.id, equals('veh_01'));
      expect(list.first.plate, equals('12345-116-16')); // Stored normalized
      expect(list.first.make, equals('Renault'));
      expect(list.first.insurerName, equals('Assurances Atlas'));
      expect(list.first.isPrimary, isTrue);

      final byIdResult = await repository.getVehicleById('veh_01');
      expect(byIdResult.isOk, isTrue);
      expect(byIdResult.valueOrNull?.model, equals('Clio 4'));
    });

    test('getPrimaryVehicle returns primary vehicle', () async {
      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_atlas',
              name: 'Assurances Atlas',
              fetchedAt: 1700000000,
            ),
          );

      await repository.saveVehicle(testVehicle);
      final primary =
          await repository.getPrimaryVehicle(ownerUid: 'usr_test_01');
      expect(primary.isOk, isTrue);
      expect(primary.valueOrNull?.id, equals('veh_01'));
    });

    test('saveVehicle offline enqueues outbox record', () async {
      when(() => connectivity.isConnected).thenReturn(false);

      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_atlas',
              name: 'Assurances Atlas',
              fetchedAt: 1700000000,
            ),
          );

      final saveResult = await repository.saveVehicle(testVehicle);
      expect(saveResult.isOk, isTrue);

      // Verify outbox entry was inserted
      final outboxEntries = await db.select(db.outboxTable).get();
      expect(outboxEntries.length, equals(1));
      expect(outboxEntries.first.type, equals('save_vehicle'));
      expect(outboxEntries.first.state, equals('pending'));
      expect(outboxEntries.first.payloadJson, contains('12345-116-16'));
    });

    test('deleteVehicle offline returns NetworkFailure (server check required)',
        () async {
      when(() => connectivity.isConnected).thenReturn(false);

      final result = await repository.deleteVehicle('veh_01');
      expect(result.isErr, isTrue);
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteVehicle online invokes backend callable and removes from Drift',
        () async {
      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_atlas',
              name: 'Assurances Atlas',
              fetchedAt: 1700000000,
            ),
          );

      await repository.saveVehicle(testVehicle);

      final deleteResult = await repository.deleteVehicle('veh_01');
      expect(deleteResult.isOk, isTrue);
      verify(() => callable.call<dynamic>({'vehicleId': 'veh_01'})).called(1);

      final getResult = await repository.getVehicleById('veh_01');
      expect(getResult.isErr, isTrue);
      expect(getResult.failureOrNull, isA<NotFoundFailure>());
    });
  });
}
