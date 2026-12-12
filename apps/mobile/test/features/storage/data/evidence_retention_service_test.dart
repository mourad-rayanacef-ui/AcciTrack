import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/storage/application/storage_providers.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';
import 'package:mobile/features/storage/data/services/drift_evidence_retention_service.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

void main() {
  group('DriftEvidenceRetentionService (T7)', () {
    late AppDatabase db;
    late Directory tempDir;
    late DateTime now;
    late TestClock clock;
    late DriftEvidenceRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      tempDir = Directory.systemTemp.createTempSync('accitrack_retention_');
      now = DateTime(2026, 7, 15, 12);
      clock = TestClock(now);
      repo = DriftEvidenceRepository(
        db: db,
        ownerUid: 'usr_1',
        clock: clock,
      );
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    Future<EvidenceItem> insertItem({
      required String id,
      required DateTime createdAt,
    }) async {
      final webpFile = File('${tempDir.path}/$id.webp')
        ..writeAsBytesSync([1, 2, 3]);
      final thumbFile = File('${tempDir.path}/${id}_thumb.webp')
        ..writeAsBytesSync([4, 5, 6]);
      final item = EvidenceItem(
        id: id,
        ownerUid: 'usr_1',
        type: EvidenceType.scene,
        webpPath: webpFile.path,
        thumbPath: thumbFile.path,
        sha256Original: 'orig_$id',
        sha256Webp: 'webp_$id',
        width: 1600,
        height: 1200,
        sizeBytes: 3,
        capturedAt: createdAt,
        createdAt: createdAt,
      );
      await repo.addEvidenceItem(item);
      return item;
    }

    test(
        'purges unlinked items at >=30d with files, keeps <30d and linked '
        'items', () async {
      final keptDay29 = await insertItem(
        id: 'evi_day29',
        createdAt: now.subtract(const Duration(days: 29)),
      );
      final expiredDay30 = await insertItem(
        id: 'evi_day30',
        createdAt: now.subtract(const Duration(days: 30)),
      );
      final expiredLinked = await insertItem(
        id: 'evi_linked_45',
        createdAt: now.subtract(const Duration(days: 45)),
      );
      await repo.linkEvidence(
        evidenceId: expiredLinked.id,
        slotKey: 'scene_photos',
        draftId: 'draft_1',
      );

      final service = DriftEvidenceRetentionService(
        db: db,
        ownerUid: 'usr_1',
        remoteConfig: const LocalRemoteConfigService(),
        clock: clock,
      );

      final res = await service.purgeExpired();
      expect((res as Ok<int>).value, 1);

      // Expired unlinked item and its files are removed.
      expect(
        await repo.getEvidenceItemById(expiredDay30.id),
        isA<Err<EvidenceItem>>(),
      );
      expect(File(expiredDay30.webpPath).existsSync(), isFalse);
      expect(File(expiredDay30.thumbPath).existsSync(), isFalse);

      // Day 29 unlinked item and Day 45 linked item are kept with files.
      expect(
        (await repo.getEvidenceItemById(keptDay29.id)).valueOrNull,
        isNotNull,
      );
      expect(File(keptDay29.webpPath).existsSync(), isTrue);
      expect(File(keptDay29.thumbPath).existsSync(), isTrue);

      expect(
        (await repo.getEvidenceItemById(expiredLinked.id)).valueOrNull,
        isNotNull,
      );
      expect(File(expiredLinked.webpPath).existsSync(), isTrue);
      expect(File(expiredLinked.thumbPath).existsSync(), isTrue);
    });

    test('honors custom storageRetentionDays from RemoteConfigService',
        () async {
      await insertItem(
        id: 'evi_day12',
        createdAt: now.subtract(const Duration(days: 12)),
      );
      await insertItem(
        id: 'evi_day5',
        createdAt: now.subtract(const Duration(days: 5)),
      );

      final service = DriftEvidenceRetentionService(
        db: db,
        ownerUid: 'usr_1',
        remoteConfig: const LocalRemoteConfigService(storageRetentionDays: 10),
        clock: clock,
      );

      final res = await service.purgeExpired();
      expect((res as Ok<int>).value, 1);
      expect(
        await repo.getEvidenceItemById('evi_day12'),
        isA<Err<EvidenceItem>>(),
      );
      expect(
        (await repo.getEvidenceItemById('evi_day5')).valueOrNull,
        isNotNull,
      );
    });

    test('computes day-25 retention warning daysLeft only on unlinked items',
        () async {
      await insertItem(
        id: 'evi_fresh_10',
        createdAt: now.subtract(const Duration(days: 10)),
      );
      await insertItem(
        id: 'evi_warn_25',
        createdAt: now.subtract(const Duration(days: 25)),
      );
      await insertItem(
        id: 'evi_linked_28',
        createdAt: now.subtract(const Duration(days: 28)),
      );
      await repo.linkEvidence(
        evidenceId: 'evi_linked_28',
        slotKey: 'added_later',
        claimId: 'clm_1',
        addedLater: true,
      );

      final container = ProviderContainer(
        overrides: [
          storageRepositoryProvider.overrideWithValue(repo),
          vehiclesRepositoryProvider.overrideWithValue(
            FakeVehiclesRepository(SeedData(clock: clock)),
          ),
          remoteConfigProvider.overrideWithValue(
            const LocalRemoteConfigService(),
          ),
          clockProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(container.dispose);

      final items = await container.read(storageItemsWithUsageProvider.future);
      final byId = {for (final e in items) e.item.id: e};

      expect(byId['evi_fresh_10']!.daysLeft, isNull);
      expect(byId['evi_warn_25']!.daysLeft, 5);
      expect(byId['evi_linked_28']!.isUsed, isTrue);
      expect(byId['evi_linked_28']!.daysLeft, isNull);
    });
  });
}
