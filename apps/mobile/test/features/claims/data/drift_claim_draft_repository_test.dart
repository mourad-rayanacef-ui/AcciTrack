import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;
  late File dbFile;
  late TestClock clock;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('accitrack_draft_drift_');
    dbFile = File(p.join(tempDir.path, 'drafts.sqlite'));
    clock = TestClock(DateTime(2026, 6, 15, 14, 30));
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'kill-and-restart preserves draft answers, groups, schema pin, '
    'clientRequestId, step, and evidence links',
    () async {
      // 1. Open database (session 1)
      var db = AppDatabase(NativeDatabase(dbFile));
      var repo = DriftClaimDraftRepository(db: db, clock: clock);
      final evidenceRepo = DriftEvidenceRepository(
        db: db,
        ownerUid: 'usr_1',
        clock: clock,
      );

      final nowSec = clock.now().millisecondsSinceEpoch ~/ 1000;
      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_atlas',
              name: 'Assurances Atlas',
              fetchedAt: nowSec,
            ),
          );
      await db.into(db.vehicleTable).insert(
            VehicleTableCompanion.insert(
              id: 'veh_01',
              ownerUid: 'usr_1',
              plate: '12345-116-16',
              make: 'Renault',
              model: 'Clio',
              year: 2021,
              insurerId: 'ins_atlas',
              policyNumber: 'POL-2026',
              policyExpiry: nowSec + 86400 * 30,
              verificationStatus: 'verified',
              updatedAt: nowSec,
            ),
          );

      await evidenceRepo.addEvidenceItem(
        EvidenceItem(
          id: 'ev_plate_1',
          ownerUid: 'usr_1',
          vehicleId: 'veh_01',
          type: EvidenceType.plate,
          webpPath: '/tmp/plate.webp',
          thumbPath: '/tmp/plate_thumb.webp',
          sha256Original: 'orig',
          sha256Webp: 'webp',
          width: 1280,
          height: 720,
          sizeBytes: 12345,
          capturedAt: clock.now(),
          createdAt: clock.now(),
        ),
      );

      final draft = ClaimDraft.create(
        id: 'draft_kill_test',
        driverUid: 'usr_1',
        currentStep: 4,
        now: clock.now(),
        answers: const {
          'vehicle': 'veh_01',
          'party_side': 'A',
          'accident_at': '2026-06-15 13:00',
          'accident_location': {
            'lat': 36.7538,
            'lng': 3.0588,
            'address': 'Alger Centre',
            'accuracyM': 8.0,
          },
          'no_other_vehicle': false,
          'other_plate': '54321-118-31',
        },
      ).copyWith(
        groups: const {
          'witnesses': [
            {'name': 'Karim S.', 'role': 'passenger_b'},
            {'name': 'Nadia B.', 'role': 'other'},
          ],
        },
      );

      final saveRes = await repo.saveDraft(draft);
      expect(saveRes, isA<Ok<ClaimDraft>>());

      await evidenceRepo.linkEvidence(
        evidenceId: 'ev_plate_1',
        slotKey: 'plate_closeup',
        draftId: draft.id,
      );

      // Verify normalized draft_answer rows directly
      final rawAnswers = await (db.select(db.draftAnswerTable)
            ..where((t) => t.draftId.equals(draft.id)))
          .get();
      expect(
        rawAnswers.where((r) => r.groupKey == 'witnesses').length,
        equals(4),
      );

      // 2. Simulate app kill (close DB) and restart (reopen DB from disk)
      await db.close();

      db = AppDatabase(NativeDatabase(dbFile));
      repo = DriftClaimDraftRepository(db: db, clock: clock);

      final loadedRes = await repo.getDraftById('draft_kill_test');
      expect(loadedRes, isA<Ok<ClaimDraft?>>());
      final loaded = (loadedRes as Ok<ClaimDraft?>).value!;

      expect(loaded.id, equals('draft_kill_test'));
      expect(loaded.schemaId, equals('claim_default'));
      expect(loaded.schemaVersion, equals(1));
      expect(loaded.currentStep, equals(4));
      expect(loaded.clientRequestId, equals(draft.clientRequestId));
      expect(loaded.vehicleId, equals('veh_01'));
      expect(loaded.answers['other_plate'], equals('54321-118-31'));
      expect(loaded.answers['accident_location'], isA<Map<String, dynamic>>());
      expect(loaded.groups['witnesses']?.length, equals(2));
      expect(loaded.groups['witnesses']?[1]['name'], equals('Nadia B.'));
      expect(loaded.evidenceSlots['plate_closeup'], equals(['ev_plate_1']));

      await db.close();
    },
  );

  test(
    'updating answers drops removed fields and deleteDraft cascades',
    () async {
    final db = AppDatabase(NativeDatabase(dbFile));
    final repo = DriftClaimDraftRepository(db: db, clock: clock);

    final draft = ClaimDraft.create(
      id: 'draft_cascade',
      driverUid: 'usr_1',
      now: clock.now(),
      answers: const {'exact_place': 'Rue A', 'other_plate': '11111-116-16'},
    );
    await repo.saveDraft(draft);

    final updated = draft.copyWith(answers: const {'exact_place': 'Rue B'});
    await repo.saveDraft(updated);

    final loaded =
        (await repo.getDraftById('draft_cascade') as Ok<ClaimDraft?>).value!;
    expect(loaded.answers.containsKey('other_plate'), isFalse);
    expect(loaded.answers['exact_place'], equals('Rue B'));

    await repo.deleteDraft('draft_cascade');
    final afterDelete =
        (await repo.getDraftById('draft_cascade') as Ok<ClaimDraft?>).value;
    expect(afterDelete, isNull);

    final remainingRows = await db.select(db.draftAnswerTable).get();
    expect(remainingRows, isEmpty);

    await db.close();
  });
}
