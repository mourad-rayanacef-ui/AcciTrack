import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/data/repositories/fake_claims_repository.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Attach later (T6)', () {
    late AppDatabase db;
    late TestClock clock;
    late DriftEvidenceRepository storageRepo;
    late FakeClaimsRepository claimsRepo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      clock = TestClock(DateTime(2026, 6, 12, 16, 45));
      storageRepo = DriftEvidenceRepository(
        db: db,
        ownerUid: 'usr_1',
        clock: clock,
      );
      claimsRepo = FakeClaimsRepository(SeedData(clock: clock));
    });

    tearDown(() async {
      await db.close();
    });

    EvidenceItem sampleItem(String id) => EvidenceItem(
          id: id,
          ownerUid: 'usr_1',
          type: EvidenceType.document,
          webpPath: '/tmp/$id.webp',
          thumbPath: '/tmp/${id}_t.webp',
          sha256Original: 'orig_$id',
          sha256Webp: 'webp_$id',
          width: 1600,
          height: 1200,
          sizeBytes: 4200,
          capturedAt: clock.now(),
          createdAt: clock.now(),
        );

    test(
        'Drift linkEvidence creates claim_draft parent row and unlinkEvidence '
        'removes only that link', () async {
      await storageRepo.addEvidenceItem(sampleItem('evi_doc_1'));

      final linkRes = await storageRepo.linkEvidence(
        evidenceId: 'evi_doc_1',
        slotKey: 'damage_photos',
        draftId: 'draft_test_1',
      );
      expect(linkRes, isA<Ok<void>>());
      expect(
        (await storageRepo.isEvidenceUsed('evi_doc_1')).valueOrNull,
        isTrue,
      );

      final unlinkRes = await storageRepo.unlinkEvidence(
        evidenceId: 'evi_doc_1',
        slotKey: 'damage_photos',
        draftId: 'draft_test_1',
      );
      expect(unlinkRes, isA<Ok<void>>());
      expect(
        (await storageRepo.isEvidenceUsed('evi_doc_1')).valueOrNull,
        isFalse,
      );
      // Photo itself remains in storage.
      expect(
        (await storageRepo.getEvidenceItemById('evi_doc_1')).valueOrNull,
        isNotNull,
      );
    });

    test(
        'ClaimFormController persists and removes evidence_link rows in Drift',
        () async {
      await storageRepo.addEvidenceItem(sampleItem('evi_step9_1'));

      final container = ProviderContainer(
        overrides: [
          storageRepositoryProvider.overrideWithValue(storageRepo),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(
        claimFormControllerProvider('draft_s9'),
        (_, __) {},
      );
      addTearDown(sub.close);

      final ctrl =
          container.read(claimFormControllerProvider('draft_s9').notifier);
      await ctrl.addEvidence('constat_front', 'evi_step9_1');

      final links =
          (await storageRepo.getEvidenceLinks('evi_step9_1')).valueOrNull;
      expect(links, hasLength(1));
      expect(links!.first.draftId, 'draft_s9');
      expect(links.first.slotKey, 'constat_front');
      expect(links.first.addedLater, isFalse);

      await ctrl.removeEvidence('constat_front', 'evi_step9_1');
      final afterRemove =
          (await storageRepo.getEvidenceLinks('evi_step9_1')).valueOrNull;
      expect(afterRemove, isEmpty);
    });

    test(
        'ClaimsController.addEvidence creates addedLater links on claimId '
        'while keeping item in storage', () async {
      await storageRepo.addEvidenceItem(sampleItem('evi_later_1'));

      final container = ProviderContainer(
        overrides: [
          storageRepositoryProvider.overrideWithValue(storageRepo),
          claimsRepositoryProvider.overrideWithValue(claimsRepo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(claimsControllerProvider.future);
      await container.read(claimsControllerProvider.notifier).addEvidence(
            'clm_01',
            ['evi_later_1'],
            notes: 'Garage invoice',
          );

      final links =
          (await storageRepo.getEvidenceLinks('evi_later_1')).valueOrNull;
      expect(links, hasLength(1));
      expect(links!.first.claimId, 'clm_01');
      expect(links.first.slotKey, 'added_later');
      expect(links.first.addedLater, isTrue);

      final items = (await storageRepo.getEvidenceItems()).valueOrNull;
      expect(items!.any((e) => e.id == 'evi_later_1'), isTrue);
    });
  });
}
