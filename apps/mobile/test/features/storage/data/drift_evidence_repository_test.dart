import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/auth/domain/entities/auth_user.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';
import 'package:mobile/features/storage/data/repositories/fake_storage_repository.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/stored_evidence_record.dart';
import 'package:path/path.dart' as p;

class _SilentAuthRepository implements AuthRepository {
  @override
  Stream<AuthUser?> watchAuthState() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase db;
  late Directory tempDir;
  late TestClock clock;
  late DriftEvidenceRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    tempDir = await Directory.systemTemp.createTemp('accitrack_drift_evi_');
    clock = TestClock(DateTime(2026, 6, 12, 12));
    repo = DriftEvidenceRepository(
      db: db,
      ownerUid: 'usr_1',
      clock: clock,
    );

    final nowSec = clock.now().millisecondsSinceEpoch ~/ 1000;
    await db.into(db.insurerTable).insert(
          InsurerTableCompanion.insert(
            id: 'ins_1',
            name: 'Atlas',
            fetchedAt: nowSec,
          ),
        );
    await db.into(db.vehicleTable).insert(
          VehicleTableCompanion.insert(
            id: 'veh_1',
            ownerUid: 'usr_1',
            plate: '12345-116-16',
            make: 'Renault',
            model: 'Clio',
            year: 2021,
            insurerId: 'ins_1',
            policyNumber: 'POL-1',
            policyExpiry: nowSec + 86400,
            verificationStatus: 'unverified',
            updatedAt: nowSec,
          ),
        );
    await db.into(db.vehicleTable).insert(
          VehicleTableCompanion.insert(
            id: 'veh_2',
            ownerUid: 'usr_1',
            plate: '54321-116-16',
            make: 'Peugeot',
            model: '208',
            year: 2022,
            insurerId: 'ins_1',
            policyNumber: 'POL-2',
            policyExpiry: nowSec + 86400,
            verificationStatus: 'unverified',
            updatedAt: nowSec,
          ),
        );
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  EvidenceItem makeItem({
    required String id,
    required EvidenceType type,
    required DateTime capturedAt,
    String ownerUid = 'usr_1',
    String? vehicleId = 'veh_1',
    String? webpPath,
    String? thumbPath,
  }) {
    return EvidenceItem(
      id: id,
      ownerUid: ownerUid,
      vehicleId: vehicleId,
      type: type,
      webpPath: webpPath ?? p.join(tempDir.path, '$id.webp'),
      thumbPath: thumbPath ?? p.join(tempDir.path, '${id}_thumb.webp'),
      sha256Original: 'orig_$id',
      sha256Webp: 'webp_$id',
      width: 1600,
      height: 1200,
      sizeBytes: 12000,
      capturedAt: capturedAt,
      createdAt: capturedAt,
    );
  }

  group('DriftEvidenceRepository', () {
    test('watches items newest first and filters by type and vehicle',
        () async {
      final t1 = DateTime(2026, 6, 10, 10);
      final t2 = DateTime(2026, 6, 11, 10);
      final t3 = DateTime(2026, 6, 12, 10);

      await repo.addEvidenceItem(
        makeItem(id: 'e1', type: EvidenceType.scene, capturedAt: t1),
      );
      await repo.addEvidenceItem(
        makeItem(
          id: 'e2',
          type: EvidenceType.plate,
          capturedAt: t2,
          vehicleId: 'veh_2',
        ),
      );
      await repo.addEvidenceItem(
        makeItem(id: 'e3', type: EvidenceType.scene, capturedAt: t3),
      );
      // Different owner should never appear.
      await repo.addEvidenceItem(
        makeItem(
          id: 'e_other',
          ownerUid: 'usr_other',
          type: EvidenceType.scene,
          capturedAt: t3,
          vehicleId: null,
        ),
      );

      final all = await repo.watchEvidenceItems().first;
      expect(all.map((r) => r.item.id).toList(), ['e3', 'e2', 'e1']);

      final scenes =
          await repo.watchEvidenceItems(type: EvidenceType.scene).first;
      expect(scenes.map((r) => r.item.id).toList(), ['e3', 'e1']);

      final veh2 = await repo.watchEvidenceItems(vehicleId: 'veh_2').first;
      expect(veh2.map((r) => r.item.id).toList(), ['e2']);
    });

    test('marks "used" state from SQL join without duplicating rows', () async {
      final t1 = DateTime(2026, 6, 12, 10);
      final t2 = DateTime(2026, 6, 12, 11);
      await repo.addEvidenceItem(
        makeItem(id: 'e_used', type: EvidenceType.scene, capturedAt: t1),
      );
      await repo.addEvidenceItem(
        makeItem(id: 'e_unused', type: EvidenceType.plate, capturedAt: t2),
      );

      // Attach e_used to two different claim slots.
      await repo.linkEvidence(
        evidenceId: 'e_used',
        slotKey: 'scene_photos',
        claimId: 'clm_1',
      );
      await repo.linkEvidence(
        evidenceId: 'e_used',
        slotKey: 'damage_photos',
        claimId: 'clm_2',
      );

      final records = await repo.watchEvidenceItems().first;
      expect(records.length, 2);

      final usedRec = records.firstWhere((r) => r.item.id == 'e_used');
      final unusedRec = records.firstWhere((r) => r.item.id == 'e_unused');

      expect(usedRec.isUsed, isTrue);
      expect(usedRec.links.length, 2);
      expect(unusedRec.isUsed, isFalse);
      expect(unusedRec.links, isEmpty);

      final byIdRes = await repo.getEvidenceRecordById('e_used');
      expect(byIdRes, isA<Ok<StoredEvidenceRecord>>());
      expect((byIdRes as Ok<StoredEvidenceRecord>).value.isUsed, isTrue);
    });

    test('delete removes webp/thumb files, evidence row, and links',
        () async {
      final webp = File(p.join(tempDir.path, 'del.webp'))
        ..writeAsBytesSync([1]);
      final thumb = File(p.join(tempDir.path, 'del_thumb.webp'))
        ..writeAsBytesSync([2]);

      await repo.addEvidenceItem(
        makeItem(
          id: 'e_del',
          type: EvidenceType.document,
          capturedAt: clock.now(),
          webpPath: webp.path,
          thumbPath: thumb.path,
        ),
      );
      await repo.linkEvidence(
        evidenceId: 'e_del',
        slotKey: 'other_driver_papers',
        claimId: 'clm_1',
      );

      expect(webp.existsSync(), isTrue);
      expect(thumb.existsSync(), isTrue);

      final delRes = await repo.deleteEvidenceItem('e_del');
      expect(delRes.isOk, isTrue);

      expect(webp.existsSync(), isFalse);
      expect(thumb.existsSync(), isFalse);

      final remainingEvidence = await db.select(db.evidenceTable).get();
      final remainingLinks = await db.select(db.evidenceLinkTable).get();
      expect(remainingEvidence, isEmpty);
      expect(remainingLinks, isEmpty);
    });
  });

  group('storageRepositoryProvider flavor selection', () {
    test('uses FakeStorageRepository for proto and DriftEvidenceRepository '
        'for dev/staging/prod', () async {
      final protoContainer = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('proto')),
        ],
      );
      addTearDown(protoContainer.dispose);
      expect(
        protoContainer.read(storageRepositoryProvider),
        isA<FakeStorageRepository>(),
      );

      for (final flavor in ['dev', 'staging', 'prod']) {
        final container = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(AppEnv(flavor)),
            appDatabaseProvider.overrideWithValue(db),
            authRepositoryProvider.overrideWithValue(_SilentAuthRepository()),
          ],
        );
        expect(
          container.read(storageRepositoryProvider),
          isA<DriftEvidenceRepository>(),
        );
        container.dispose();
      }
    });
  });
}
