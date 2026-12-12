import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/data/repositories/firebase_staff_claims_repository.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

class _MockFunctions extends Mock implements FirebaseFunctions {}

class _MockCallable extends Mock implements HttpsCallable {}

class _MockCallableResult extends Mock
    implements HttpsCallableResult<dynamic> {}

// ignore: subtype_of_sealed_class
class _MockCollectionRef extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _MockDocRef extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _MockDocSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _MockQuery extends Mock implements Query<Map<String, dynamic>> {}

class _MockQuerySnapshot extends Mock
    implements QuerySnapshot<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _MockQueryDocSnapshot extends Mock
    implements QueryDocumentSnapshot<Map<String, dynamic>> {}

class _MockSnapshotMetadata extends Mock implements SnapshotMetadata {}

void main() {
  group('FirebaseStaffClaimsRepository Queue (S8.2)', () {
    test('loads queue with a single query and zero per-row reads', () async {
      final firestore = _MockFirestore();
      final collection = _MockCollectionRef();
      final query = _MockQuery();
      final snap = _MockQuerySnapshot();
      final metadata = _MockSnapshotMetadata();
      final doc1 = _MockQueryDocSnapshot();
      final doc2 = _MockQueryDocSnapshot();

      when(() => firestore.collection('claims')).thenReturn(collection);
      when(
        () => collection.where('insurerId', isEqualTo: 'ins_atlas'),
      ).thenReturn(query);
      when(
        () => query.where('status', isEqualTo: any(named: 'isEqualTo')),
      ).thenReturn(query);
      when(
        () => query.where('branchId', isEqualTo: any(named: 'isEqualTo')),
      ).thenReturn(query);
      when(
        () => query.orderBy('submittedAt', descending: true),
      ).thenReturn(query);
      when(() => query.limit(25)).thenReturn(query);
      when(query.get).thenAnswer((_) async => snap);

      when(() => metadata.isFromCache).thenReturn(false);
      when(() => snap.metadata).thenReturn(metadata);
      when(() => snap.docs).thenReturn([doc1, doc2]);

      final now = DateTime.utc(2026, 12, 7, 10);
      when(() => doc1.id).thenReturn('clm_1');
      when(doc1.data).thenReturn({
        'claimNumber': 'ACC-2026-000001',
        'driverUid': 'drv_1',
        'driverName': 'Lina M.',
        'plateKey': '48210-118-31',
        'vehicleLabel': 'Peugeot 208',
        'insurerId': 'ins_atlas',
        'branchId': 'br_atlas_01',
        'status': 'awaiting_review',
        'submittedAt': Timestamp.fromDate(now),
        'statusUpdatedAt': Timestamp.fromDate(now),
        'addedLaterCount': 1,
        'hasInjuries': true,
        'unreadForStaff': 2,
      });

      when(() => doc2.id).thenReturn('clm_2');
      when(doc2.data).thenReturn({
        'claimNumber': 'ACC-2026-000002',
        'driverUid': 'drv_2',
        'driverName': 'Amine B.',
        'plateKey': '12345-116-16',
        'vehicleLabel': 'Renault Clio',
        'insurerId': 'ins_atlas',
        'branchId': 'br_atlas_01',
        'status': 'awaiting_review',
        'submittedAt': Timestamp.fromDate(now),
        'statusUpdatedAt': Timestamp.fromDate(now),
        'addedLaterCount': 0,
        'hasInjuries': false,
        'unreadForStaff': 0,
      });

      final repo = FirebaseStaffClaimsRepository(
        firestore: firestore,
        clock: TestClock(now),
      );
      final res = await repo.fetchQueuePage(
        insurerId: 'ins_atlas',
        tab: StaffQueueTab.newest,
        branchId: 'br_atlas_01',
      );

      expect(res, isA<Ok<StaffQueuePage>>());
      final page = (res as Ok<StaffQueuePage>).value;
      expect(page.items, hasLength(2));
      expect(page.items.first.addedLaterCount, 1);
      expect(page.items.first.hasInjuries, isTrue);
      expect(page.items.first.unreadForStaff, 2);
      expect(page.items.first.status, ClaimStatus.awaitingReview);

      // Strictly 1 query read, zero per-row doc() reads.
      verify(query.get).called(1);
      verifyNever(() => firestore.collection('users'));
      verifyNever(() => firestore.collection('vehicles'));
      verifyNever(() => collection.doc(any()));
    });

    test('passes cursor via startAfterDocument and normalizes plate search',
        () async {
      final firestore = _MockFirestore();
      final collection = _MockCollectionRef();
      final query = _MockQuery();
      final snap = _MockQuerySnapshot();
      final metadata = _MockSnapshotMetadata();
      final cursorDoc = _MockQueryDocSnapshot();

      when(() => firestore.collection('claims')).thenReturn(collection);
      when(
        () => collection.where('insurerId', isEqualTo: 'ins_atlas'),
      ).thenReturn(query);
      when(
        () => query.where('plateKey', isEqualTo: '12345-116-16'),
      ).thenReturn(query);
      when(
        () => query.orderBy('submittedAt', descending: true),
      ).thenReturn(query);
      when(() => query.startAfterDocument(cursorDoc)).thenReturn(query);
      when(() => query.limit(25)).thenReturn(query);
      when(query.get).thenAnswer((_) async => snap);
      when(() => metadata.isFromCache).thenReturn(false);
      when(() => snap.metadata).thenReturn(metadata);
      when(() => snap.docs).thenReturn(const []);

      final repo = FirebaseStaffClaimsRepository(firestore: firestore);
      final res = await repo.fetchQueuePage(
        insurerId: 'ins_atlas',
        tab: StaffQueueTab.all,
        filter: const StaffQueueFilter(searchQuery: '12345 116 16'),
        cursor: cursorDoc,
      );

      expect(res, isA<Ok<StaffQueuePage>>());
      verify(
        () => query.where('plateKey', isEqualTo: '12345-116-16'),
      ).called(1);
      verify(() => query.startAfterDocument(cursorDoc)).called(1);
    });
  });

  group('FirebaseStaffClaimsRepository Case Review & Policy (S8.3)', () {
    test('loadCaseReviewParallel reads claim, answers, evidence, events, info',
        () async {
      final firestore = _MockFirestore();
      final claimsCol = _MockCollectionRef();
      final claimDocRef = _MockDocRef();
      final claimSnap = _MockDocSnapshot();

      final sectionsCol = _MockCollectionRef();
      final answersDocRef = _MockDocRef();
      final answersSnap = _MockDocSnapshot();

      final evidenceCol = _MockCollectionRef();
      final evidenceQ = _MockQuery();
      final evidenceSnap = _MockQuerySnapshot();

      final eventsCol = _MockCollectionRef();
      final eventsQ = _MockQuery();
      final eventsSnap = _MockQuerySnapshot();

      final infoCol = _MockCollectionRef();
      final infoQ = _MockQuery();
      final infoSnap = _MockQuerySnapshot();

      final now = DateTime.utc(2026, 12, 7, 10);

      when(() => firestore.collection('claims')).thenReturn(claimsCol);
      when(() => claimsCol.doc('clm_1')).thenReturn(claimDocRef);
      when(claimDocRef.get).thenAnswer((_) async => claimSnap);
      when(() => claimSnap.exists).thenReturn(true);
      when(() => claimSnap.id).thenReturn('clm_1');
      when(claimSnap.data).thenReturn({
        'claimNumber': 'ACC-2026-000001',
        'driverUid': 'drv_1',
        'driverName': 'Amine B.',
        'vehicleId': 'veh_1',
        'plateKey': '12345-116-16',
        'vehicleLabel': 'Renault Clio 2021',
        'insurerId': 'ins_atlas',
        'branchId': 'br_atlas_01',
        'status': 'under_review',
        'submittedAt': Timestamp.fromDate(now),
        'statusUpdatedAt': Timestamp.fromDate(now),
      });

      when(() => claimDocRef.collection('sections')).thenReturn(sectionsCol);
      when(() => sectionsCol.doc('answers')).thenReturn(answersDocRef);
      when(answersDocRef.get).thenAnswer((_) async => answersSnap);
      when(() => answersSnap.exists).thenReturn(true);
      when(answersSnap.data).thenReturn({
        'answers': {'party_side': 'A'},
        'notes': 'Minor bump',
      });

      when(() => claimDocRef.collection('evidence')).thenReturn(evidenceCol);
      when(() => evidenceCol.orderBy('uploadedAt')).thenReturn(evidenceQ);
      when(evidenceQ.get).thenAnswer((_) async => evidenceSnap);
      when(() => evidenceSnap.docs).thenReturn(const []);

      when(() => claimDocRef.collection('events')).thenReturn(eventsCol);
      when(() => eventsCol.orderBy('at')).thenReturn(eventsQ);
      when(eventsQ.get).thenAnswer((_) async => eventsSnap);
      when(() => eventsSnap.docs).thenReturn(const []);

      when(() => claimDocRef.collection('infoResponses')).thenReturn(infoCol);
      when(() => infoCol.orderBy('answeredAt')).thenReturn(infoQ);
      when(infoQ.get).thenAnswer((_) async => infoSnap);
      when(() => infoSnap.docs).thenReturn(const []);

      final repo = FirebaseStaffClaimsRepository(
        firestore: firestore,
        clock: TestClock(now),
      );
      final res = await repo.loadCaseReviewParallel('clm_1');

      expect(res, isA<Ok<ClaimDetailBundle>>());
      final bundle = (res as Ok<ClaimDetailBundle>).value;
      expect(bundle.claim.id, 'clm_1');
      expect(bundle.answers?.answers['party_side'], 'A');
      expect(bundle.answers?.notes, 'Minor bump');
    });

    test('verifyPolicy invokes verifyPolicy callable with strict payload',
        () async {
      final firestore = _MockFirestore();
      final functions = _MockFunctions();
      final callable = _MockCallable();
      final callRes = _MockCallableResult();

      when(() => functions.httpsCallable('verifyPolicy')).thenReturn(callable);
      when(() => callable.call<dynamic>(any<Object?>()))
          .thenAnswer((_) async => callRes);
      when(() => callRes.data).thenReturn({'status': 'verified'});

      final repo = FirebaseStaffClaimsRepository(
        firestore: firestore,
        functions: functions,
      );
      final res = await repo.verifyPolicy(
        claimId: 'clm_1',
        vehicleId: 'veh_1',
        result: 'verified',
      );

      expect(res, isA<Ok<String>>());
      expect((res as Ok<String>).value, 'verified');
      verify(
        () => callable.call<dynamic>({
          'claimId': 'clm_1',
          'vehicleId': 'veh_1',
          'result': 'verified',
        }),
      ).called(1);
    });

    test('setPlateCheck invokes setPlateCheck callable and maps result',
        () async {
      final firestore = _MockFirestore();
      final functions = _MockFunctions();
      final callable = _MockCallable();
      final callRes = _MockCallableResult();

      when(() => functions.httpsCallable('setPlateCheck')).thenReturn(callable);
      when(() => callable.call<dynamic>(any<Object?>()))
          .thenAnswer((_) async => callRes);
      when(() => callRes.data).thenReturn({
        'claimId': 'clm_1',
        'plateCheck': {
          'result': 'match',
          'by': 'adj_1',
          'at': '2026-12-07T10:00:00.000Z',
        },
      });

      final repo = FirebaseStaffClaimsRepository(
        firestore: firestore,
        functions: functions,
      );
      final res = await repo.setPlateCheck(claimId: 'clm_1', result: 'match');

      expect(res, isA<Ok<PlateCheckResult>>());
      final pc = (res as Ok<PlateCheckResult>).value;
      expect(pc.result, 'match');
      expect(pc.by, 'adj_1');
      verify(
        () => callable.call<dynamic>({
          'claimId': 'clm_1',
          'result': 'match',
        }),
      ).called(1);
    });
  });

  group('FirebaseStaffClaimsRepository transitionClaim (S8.5)', () {
    test('assign, requestInfo, reject, approve, close call transitionClaim',
        () async {
      final firestore = _MockFirestore();
      final claimsCol = _MockCollectionRef();
      final claimDocRef = _MockDocRef();
      final claimSnap = _MockDocSnapshot();
      final functions = _MockFunctions();
      final callable = _MockCallable();
      final callRes = _MockCallableResult();
      final now = DateTime.utc(2026, 12, 7, 12);

      when(() => firestore.collection('claims')).thenReturn(claimsCol);
      when(() => claimsCol.doc('clm_1')).thenReturn(claimDocRef);
      when(claimDocRef.get).thenAnswer((_) async => claimSnap);
      when(() => claimSnap.exists).thenReturn(true);
      when(() => claimSnap.id).thenReturn('clm_1');
      when(claimSnap.data).thenReturn({
        'claimNumber': 'ACC-2026-000101',
        'driverUid': 'drv_1',
        'driverName': 'Karim Benali',
        'plateKey': '12345-116-16',
        'vehicleLabel': 'Renault Clio 2021',
        'insurerId': 'ins_atlas',
        'branchId': 'br_atlas_01',
        'status': 'under_review',
        'submittedAt': Timestamp.fromDate(now),
        'statusUpdatedAt': Timestamp.fromDate(now),
      });

      when(() => functions.httpsCallable('transitionClaim'))
          .thenReturn(callable);
      when(() => callable.call<dynamic>(any<Object?>()))
          .thenAnswer((_) async => callRes);
      when(() => callRes.data).thenReturn({'claimId': 'clm_1'});

      final repo = FirebaseStaffClaimsRepository(
        firestore: firestore,
        functions: functions,
        clock: TestClock(now),
      );

      expect(
        await repo.assignClaim(
          claimId: 'clm_1',
          adjusterUid: 'adj_1',
          adjusterName: 'Samir',
        ),
        isA<Ok<ClaimSummary>>(),
      );
      expect(
        await repo.requestInfo(
          claimId: 'clm_1',
          items: const [
            InfoRequestItemInput(
              type: InfoRequestItemType.photo,
              label: 'Plate close-up',
            ),
          ],
          message: 'Please send',
        ),
        isA<Ok<ClaimSummary>>(),
      );
      expect(
        await repo.rejectClaim(
          claimId: 'clm_1',
          reasonCode: 'plate_mismatch',
          note: 'Plate photo does not match vehicle.',
        ),
        isA<Ok<ClaimSummary>>(),
      );
      expect(
        await repo.approveClaim(
          claimId: 'clm_1',
          officeVisit: ApproveVisitInput(
            branchId: 'br_atlas_01',
            windowStart: now.add(const Duration(days: 2, hours: 9)),
            windowEnd: now.add(const Duration(days: 2, hours: 12)),
            documents: const ['Signed paper constat'],
            approvedAmountDzd: 85000,
          ),
        ),
        isA<Ok<ClaimSummary>>(),
      );
      expect(await repo.closeClaim(claimId: 'clm_1'), isA<Ok<ClaimSummary>>());

      verify(() => callable.call<dynamic>(any<Object?>())).called(5);
    });
  });
}
