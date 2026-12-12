// ignore_for_file: subtype_of_sealed_class

import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/dedupe/in_flight_deduper.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/data/repositories/cached_form_schema_repository.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema_migrator.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

class _MockCollectionRef extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

class _MockDocRef extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

class _MockDocSnap extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> loadAssetSchema() {
    final file = File('assets/forms/claim_form.v1.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  test(
    'End-to-end schema chain: remote v2 -> Drift kv_cache -> offline stale -> '
    'bundled fallback and draft migration',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = TestClock(DateTime.utc(2026, 6, 15, 12));
      final kvCache = DriftKvCacheStore(db, clock: clock);
      final deduper = InFlightDeduper();

      final baseV1 = loadAssetSchema();
      final publishedV2 = Map<String, dynamic>.from(baseV1)
        ..['version'] = 2
        ..['publishedAt'] = Timestamp.fromDate(DateTime.utc(2026, 6))
        ..['status'] = 'published';

      final mockFs = _MockFirestore();
      final schemasCol = _MockCollectionRef();
      final schemaDoc = _MockDocRef();
      final versionsCol = _MockCollectionRef();
      final v2Doc = _MockDocRef();
      final metaSnap = _MockDocSnap();
      final v2Snap = _MockDocSnap();

      when(() => mockFs.collection('formSchemas')).thenReturn(schemasCol);
      when(() => schemasCol.doc('claim_default')).thenReturn(schemaDoc);
      when(schemaDoc.get).thenAnswer((_) async => metaSnap);
      when(() => metaSnap.exists).thenReturn(true);
      when(metaSnap.data).thenReturn({
        'schemaId': 'claim_default',
        'currentVersion': 2,
        'status': 'published',
      });

      when(() => schemaDoc.collection('versions')).thenReturn(versionsCol);
      when(() => versionsCol.doc('2')).thenReturn(v2Doc);
      when(v2Doc.get).thenAnswer((_) async => v2Snap);
      when(() => v2Snap.exists).thenReturn(true);
      when(v2Snap.data).thenReturn(publishedV2);

      // 1. Online fetch normalizes Firestore Timestamp and caches into
      // kv_cache.
      final onlineRepo = CachedFormSchemaRepository(
        firestore: mockFs,
        kvCache: kvCache,
        deduper: deduper,
      );
      final remoteRes = await onlineRepo.getLatestSchema();
      expect(remoteRes.valueOrNull?.version, 2);

      // 2. Offline & stale past 7d TTL still serves cached v2 from kv_cache.
      clock.advance(const Duration(days: 10));
      when(schemaDoc.get).thenThrow(Exception('offline'));
      final cachedRes = await onlineRepo.getLatestSchema();
      expect(cachedRes.valueOrNull?.version, 2);

      // 3. Migrate a pinned expired v1 draft to fetched v2 & persist in Drift.
      final expiredV1 = ClaimFormSchema.fromJson({
        ...baseV1,
        'status': 'deprecated',
        'acceptedUntil': '2026-06-10T00:00:00Z',
      });
      final draftRepo = DriftClaimDraftRepository(db: db, clock: clock);
      final v1Draft = ClaimDraft(
        id: 'drf_e2e_1',
        driverUid: 'usr_driver_01',
        clientRequestId: 'req_1',
        currentStep: 2,
        answers: const {'exact_place': 'Hydra'},
        createdAt: clock.now(),
        updatedAt: clock.now(),
      );
      await draftRepo.saveDraft(v1Draft);

      final mig = FormSchemaMigrator.migrate(
        fromSchema: expiredV1,
        toSchema: remoteRes.valueOrNull!,
        draft: v1Draft,
        now: clock.now(),
      );
      expect(mig.draft.schemaVersion, 2);
      await draftRepo.saveDraft(mig.draft);
      final reloaded = (await draftRepo.getDraftById('drf_e2e_1')).valueOrNull;
      expect(reloaded?.schemaVersion, 2);
      expect(reloaded?.answers['exact_place'], 'Hydra');
    },
  );
}
