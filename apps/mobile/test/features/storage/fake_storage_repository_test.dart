import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/features/storage/data/repositories/fake_storage_repository.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

void main() {
  group('FakeStorageRepository', () {
    late SeedData seedData;
    late FakeStorageRepository repo;

    setUp(() {
      seedData = SeedData();
      repo = FakeStorageRepository(seedData);
    });

    test('getEvidenceItems returns all seeded items', () async {
      final res = await repo.getEvidenceItems();
      expect(res.isOk, isTrue);
      final items = res.valueOrNull!;
      expect(items.length, 9);
    });

    test('getEvidenceItems filters by type', () async {
      final res = await repo.getEvidenceItems(type: EvidenceType.scene);
      expect(res.isOk, isTrue);
      final items = res.valueOrNull!;
      expect(items.length, 2);
      expect(items.first.type, EvidenceType.scene);
    });

    test('isEvidenceUsed checks if item is linked', () async {
      final used = await repo.isEvidenceUsed('evi_02');
      expect(used.isOk, isTrue);
      expect(used.valueOrNull, isTrue);

      final unused = await repo.isEvidenceUsed('evi_01');
      expect(unused.isOk, isTrue);
      expect(unused.valueOrNull, isFalse);
    });

    test('addEvidenceItem inserts new item at beginning', () async {
      final now = DateTime.now();
      final newItem = EvidenceItem(
        id: 'evi_new',
        ownerUid: 'usr_driver_01',
        type: EvidenceType.damage,
        webpPath: 'storage/evi_new.webp',
        thumbPath: 'storage/evi_new_thumb.webp',
        sha256Original: 'hash1',
        sha256Webp: 'hash2',
        width: 1000,
        height: 1000,
        sizeBytes: 150000,
        capturedAt: now,
        createdAt: now,
      );

      final addRes = await repo.addEvidenceItem(newItem);
      expect(addRes.isOk, isTrue);

      final list = (await repo.getEvidenceItems()).valueOrNull!;
      expect(list.first.id, 'evi_new');
    });

    test('deleteEvidenceItem removes item and its links', () async {
      await repo.deleteEvidenceItem('evi_01');
      final itemRes = await repo.getEvidenceItemById('evi_01');
      expect(itemRes.isErr, isTrue);

      final used = await repo.isEvidenceUsed('evi_01');
      expect(used.valueOrNull, isFalse);
    });
  });
}
