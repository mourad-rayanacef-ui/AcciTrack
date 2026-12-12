import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/outbox/firebase_command_transport.dart';

void main() {
  group('FirebaseCommandTransport (S6.4)', () {
    test('maps FirebaseFunctionsException domain codes accurately', () {
      expect(
        FirebaseCommandTransport.mapFunctionsException(
          FirebaseFunctionsException(
            message: 'entitlement',
            code: 'failed-precondition',
            details: const {'code': 'entitlement_required', 'feature': 'claim'},
          ),
        ),
        isA<EntitlementFailure>().having((e) => e.feature, 'feature', 'claim'),
      );

      expect(
        FirebaseCommandTransport.mapFunctionsException(
          FirebaseFunctionsException(
            message: 'outdated',
            code: 'failed-precondition',
            details: const {'code': 'schema_outdated'},
          ),
        ),
        isA<SchemaOutdatedFailure>(),
      );

      expect(
        FirebaseCommandTransport.mapFunctionsException(
          FirebaseFunctionsException(
            message: 'invalid',
            code: 'invalid-argument',
            details: const {
              'code': 'validation_failed',
              'fields': {'accident_at': 'date_in_future'},
            },
          ),
        ),
        isA<ValidationFailure>(),
      );

      expect(
        FirebaseCommandTransport.mapFunctionsException(
          FirebaseFunctionsException(
            message: 'offline',
            code: 'unavailable',
          ),
        ),
        isA<NetworkFailure>(),
      );
    });

    test('rejects missing evidence or >=2MB files before upload', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final transport = FirebaseCommandTransport(db: db);

      final missingRes = await transport.uploadEvidence(
        evidenceId: '11111111-2222-4333-8444-555555555555',
        uid: 'usr_1',
      );
      expect(missingRes.isErr, isTrue);
      expect(missingRes.failureOrNull, isA<NotFoundFailure>());

      final tmpDir = await Directory.systemTemp.createTemp('s64_test_');
      addTearDown(() => tmpDir.delete(recursive: true));
      final bigFile = File('${tmpDir.path}/big.webp')
        ..writeAsBytesSync(List<int>.filled(2 * 1024 * 1024, 1));
      final thumbFile = File('${tmpDir.path}/big_thumb.webp')
        ..writeAsBytesSync([1, 2, 3, 4]);

      const sec = 1750000000;
      const evId = '11111111-2222-4333-8444-555555555556';
      await db.into(db.evidenceTable).insert(
            EvidenceTableCompanion.insert(
              id: evId,
              ownerUid: 'usr_1',
              type: 'scene',
              webpPath: bigFile.path,
              thumbPath: thumbFile.path,
              sha256Original: 'a' * 64,
              sha256Webp: 'b' * 64,
              width: 1600,
              height: 1200,
              sizeBytes: bigFile.lengthSync(),
              capturedAt: sec,
              createdAt: sec,
            ),
          );

      final sizeRes = await transport.uploadEvidence(
        evidenceId: evId,
        uid: 'usr_1',
      );
      expect(sizeRes.isErr, isTrue);
      expect(sizeRes.failureOrNull, isA<EvidenceTooLargeFailure>());
    });
  });
}
