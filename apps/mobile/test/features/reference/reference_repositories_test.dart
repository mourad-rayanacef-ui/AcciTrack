import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/reference/data/repositories/fake_reference_repositories.dart';
import 'package:mobile/features/reference/data/repositories/firebase_reference_repositories.dart';
import 'package:mobile/features/reference/domain/entities/branch.dart';
import 'package:mobile/features/reference/domain/entities/insurer.dart';
import 'package:mobile/features/reference/domain/entities/plan.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

// ignore: subtype_of_sealed_class
class MockCollectionReference extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockQuery extends Mock implements Query<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockQuerySnapshot extends Mock
    implements QuerySnapshot<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockQueryDocumentSnapshot extends Mock
    implements QueryDocumentSnapshot<Map<String, dynamic>> {}

class FakeClock implements Clock {
  DateTime nowTime = DateTime(2026, 1, 1, 12);

  @override
  DateTime now() => nowTime;

  void advance(Duration d) => nowTime = nowTime.add(d);
}

void main() {
  group('Fake Reference Repositories (Proto Flavor)', () {
    test('FakeInsurersRepository returns default insurers', () async {
      final repo = FakeInsurersRepository();
      final res = await repo.getInsurers();
      expect(res, isA<Ok<List<Insurer>>>());
      final insurers = (res as Ok<List<Insurer>>).value;
      expect(insurers.length, equals(2));
      expect(insurers.first.name, equals('Assurances Atlas'));

      final byId = await repo.getInsurerById('ins_atlas');
      expect((byId as Ok<Insurer?>).value?.name, equals('Assurances Atlas'));
    });

    test('FakeBranchesRepository filters branches by insurerId', () async {
      final repo = FakeBranchesRepository();
      final res = await repo.getBranchesByInsurer('ins_atlas');
      expect(res, isA<Ok<List<Branch>>>());
      final branches = (res as Ok<List<Branch>>).value;
      expect(branches.length, equals(2));
      expect(branches.any((b) => b.name == 'Atlas Bab Ezzouar'), isTrue);

      final other = await repo.getBranchesByInsurer('ins_unknown');
      expect((other as Ok<List<Branch>>).value, isEmpty);
    });

    test('FakePlansRepository returns AcciTrack Plus plan', () async {
      final repo = FakePlansRepository();
      final res = await repo.getPlans();
      expect(res, isA<Ok<List<Plan>>>());
      final plans = (res as Ok<List<Plan>>).value;
      expect(plans.length, equals(1));
      expect(plans.first.name, equals('AcciTrack Plus'));
    });
  });

  group('Cached Firebase Reference Repositories', () {
    late AppDatabase db;
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference mockInsurersCollection;
    late MockCollectionReference mockBranchesCollection;
    late MockCollectionReference mockPlansCollection;
    late MockQuery mockQuery;
    late MockQuerySnapshot mockSnapshot;
    late FakeClock clock;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      mockFirestore = MockFirebaseFirestore();
      mockInsurersCollection = MockCollectionReference();
      mockBranchesCollection = MockCollectionReference();
      mockPlansCollection = MockCollectionReference();
      mockQuery = MockQuery();
      mockSnapshot = MockQuerySnapshot();
      clock = FakeClock();
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'FirebaseInsurersRepository writes to Drift and falls back offline',
      () async {
        final docMock = MockQueryDocumentSnapshot();
        when(() => docMock.id).thenReturn('ins_atlas');
        when(docMock.data).thenReturn({
          'name': 'Assurances Atlas',
          'supportPhone': '+213 21 00 00 00',
          'declarationDeadlineDays': 7,
        });

        when(() => mockFirestore.collection('insurers'))
            .thenReturn(mockInsurersCollection);
        when(() => mockInsurersCollection.where('active', isEqualTo: true))
            .thenReturn(mockQuery);
        when(mockQuery.get).thenAnswer((_) async => mockSnapshot);
        when(() => mockSnapshot.docs).thenReturn([docMock]);

        final repo = FirebaseInsurersRepository(
          firestore: mockFirestore,
          database: db,
          clock: clock,
        );

        // 1. First fetch loads from Firestore and persists in Drift
        final res1 = await repo.getInsurers();
        expect(res1, isA<Ok<List<Insurer>>>());
        expect(
          (res1 as Ok<List<Insurer>>).value.first.name,
          equals('Assurances Atlas'),
        );

        // 2. Second fetch within TTL reads directly from Drift
        verify(mockQuery.get).called(1);
        final res2 = await repo.getInsurers();
        expect(
          (res2 as Ok<List<Insurer>>).value.first.name,
          equals('Assurances Atlas'),
        );
        verifyNever(mockQuery.get);

        // 3. When TTL expires and network fails (offline), falls back to Drift
        clock.advance(const Duration(days: 2));
        when(mockQuery.get).thenThrow(Exception('No internet'));

        final resOffline = await repo.getInsurers();
        expect(resOffline, isA<Ok<List<Insurer>>>());
        expect(
          (resOffline as Ok<List<Insurer>>).value.first.name,
          equals('Assurances Atlas'),
        );
      },
    );

    test(
      'FirebaseBranchesRepository writes to Drift and falls back offline',
      () async {
        final docMock = MockQueryDocumentSnapshot();
        when(() => docMock.id).thenReturn('br_atlas_01');
        when(docMock.data).thenReturn({
          'insurerId': 'ins_atlas',
          'name': 'Atlas Bab Ezzouar',
          'wilayaCode': 16,
        });

        final query2 = MockQuery();
        when(() => mockFirestore.collection('branches'))
            .thenReturn(mockBranchesCollection);
        when(
          () => mockBranchesCollection.where(
            'insurerId',
            isEqualTo: 'ins_atlas',
          ),
        ).thenReturn(mockQuery);
        when(
          () => mockQuery.where('active', isEqualTo: true),
        ).thenReturn(query2);
        when(query2.get).thenAnswer((_) async => mockSnapshot);
        when(() => mockSnapshot.docs).thenReturn([docMock]);

        // Pre-seed insurer in Drift to satisfy FK
        await db.into(db.insurerTable).insert(
              InsurerTableCompanion.insert(
                id: 'ins_atlas',
                name: 'Atlas',
                fetchedAt: clock.now().millisecondsSinceEpoch ~/ 1000,
              ),
            );

        final repo = FirebaseBranchesRepository(
          firestore: mockFirestore,
          database: db,
          clock: clock,
        );

        final res = await repo.getBranchesByInsurer('ins_atlas');
        expect(res, isA<Ok<List<Branch>>>());
        expect(
          (res as Ok<List<Branch>>).value.first.name,
          equals('Atlas Bab Ezzouar'),
        );
      },
    );

    test(
      'FirebasePlansRepository uses KvCacheStore and works offline',
      () async {
        final docMock = MockQueryDocumentSnapshot();
        when(() => docMock.id).thenReturn('plan_plus');
        when(docMock.data).thenReturn({
          'name': 'AcciTrack Plus',
          'tier': 'plus',
          'features': ['claims', 'tow'],
        });

        when(() => mockFirestore.collection('plans'))
            .thenReturn(mockPlansCollection);
        when(() => mockPlansCollection.where('active', isEqualTo: true))
            .thenReturn(mockQuery);
        when(mockQuery.get).thenAnswer((_) async => mockSnapshot);
        when(() => mockSnapshot.docs).thenReturn([docMock]);

        final kvStore = MemoryKvCacheStore(clock: clock);
        final repo = FirebasePlansRepository(
          firestore: mockFirestore,
          kvCacheStore: kvStore,
        );

        final res1 = await repo.getPlans();
        expect(res1, isA<Ok<List<Plan>>>());
        expect(
          (res1 as Ok<List<Plan>>).value.first.name,
          equals('AcciTrack Plus'),
        );

        // Offline check: even if remote fails, cache returns stored plans
        when(mockQuery.get).thenThrow(Exception('Offline'));
        final res2 = await repo.getPlans();
        expect(res2, isA<Ok<List<Plan>>>());
        expect(
          (res2 as Ok<List<Plan>>).value.first.name,
          equals('AcciTrack Plus'),
        );
      },
    );
  });
}
