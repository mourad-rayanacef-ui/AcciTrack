import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/dedupe/in_flight_deduper.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/data/repositories/cached_form_schema_repository.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

// ignore: subtype_of_sealed_class
class _MockCollectionRef extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _MockDocRef extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _MockDocSnap extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  final bundledJson =
      File('assets/forms/claim_form.v1.json').readAsStringSync();

  test(
    'fallback chain: Firestore remote -> kv_cache -> bundled asset',
    () async {
      final clock = TestClock(DateTime(2026, 6, 15, 12));
      final kvCache = MemoryKvCacheStore(clock: clock);
      final deduper = InFlightDeduper();

      // 1. Remote succeeds (v2) and populates kv_cache
      final fs = _MockFirestore();
      final rootCol = _MockCollectionRef();
      final metaDoc = _MockDocRef();
      final metaSnap = _MockDocSnap();
      final versionsCol = _MockCollectionRef();
      final verDoc = _MockDocRef();
      final verSnap = _MockDocSnap();

      final remoteV2 = {
        'schemaId': 'claim_default',
        'version': 2,
        'status': 'published',
        'sections': [
          {
            'key': 'vehicle',
            'step': 1,
            'title': {'en': 'Remote Vehicle v2'},
            'items': [
              {'key': 'vehicle', 'type': 'vehicleRef', 'required': true},
            ],
          },
        ],
      };

      when(() => fs.collection('formSchemas')).thenReturn(rootCol);
      when(() => rootCol.doc('claim_default')).thenReturn(metaDoc);
      when(metaDoc.get).thenAnswer((_) async => metaSnap);
      when(() => metaSnap.exists).thenReturn(true);
      when(metaSnap.data).thenReturn({'currentVersion': 2});
      when(() => metaDoc.collection('versions')).thenReturn(versionsCol);
      when(() => versionsCol.doc('2')).thenReturn(verDoc);
      when(verDoc.get).thenAnswer((_) async => verSnap);
      when(() => verSnap.exists).thenReturn(true);
      when(verSnap.data).thenReturn(remoteV2);

      final repoOnline = CachedFormSchemaRepository(
        firestore: fs,
        kvCache: kvCache,
        deduper: deduper,
        assetLoader: (_) async => bundledJson,
      );

      final remoteRes = await repoOnline.getLatestSchema();
      expect(remoteRes, isA<Ok<ClaimFormSchema>>());
      expect((remoteRes as Ok<ClaimFormSchema>).value.version, equals(2));

      // 2. Remote fails/offline -> falls back to kv_cache (v2)
      when(metaDoc.get).thenThrow(Exception('offline'));
      final cacheRes = await repoOnline.getLatestSchema();
      expect(cacheRes, isA<Ok<ClaimFormSchema>>());
      expect((cacheRes as Ok<ClaimFormSchema>).value.version, equals(2));

      // 3. Empty kv_cache & offline -> falls back to bundled asset (v1)
      await kvCache.clear();
      final bundledRes = await repoOnline.getLatestSchema();
      expect(bundledRes, isA<Ok<ClaimFormSchema>>());
      final bundled = (bundledRes as Ok<ClaimFormSchema>).value;
      expect(bundled.version, equals(1));
      expect(
        bundled.sections.length,
        equals(
          ((jsonDecode(bundledJson) as Map)['sections'] as List).length,
        ),
      );
    },
  );
}
