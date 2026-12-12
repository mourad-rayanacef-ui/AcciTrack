import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Drift Database & Schema v1 Migration Tests', () {
    test('schemaVersion is 1', () {
      expect(db.schemaVersion, equals(1));
    });

    test('can insert and query all 11 tables using Drift typed API', () async {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      // 1. Insurer
      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_atlas',
              name: 'Assurances Atlas',
              supportPhone: const Value('+213550123456'),
              declarationDeadlineDays: const Value(7),
              fetchedAt: now,
            ),
          );
      final insurers = await db.select(db.insurerTable).get();
      expect(insurers.length, equals(1));
      expect(insurers.first.name, equals('Assurances Atlas'));

      // 2. Branch
      await db.into(db.branchTable).insert(
            BranchTableCompanion.insert(
              id: 'br_oran',
              insurerId: 'ins_atlas',
              name: 'Atlas Oran Centre',
              address: const Value("10 Rue Larbi Ben M'hidi"),
              wilayaCode: const Value(31),
              lat: const Value(35.6987),
              lng: const Value(-0.6349),
              phone: const Value('+21341234567'),
              hoursText: const Value('08:00 - 16:30'),
              fetchedAt: now,
            ),
          );
      final branches = await db.select(db.branchTable).get();
      expect(branches.length, equals(1));
      expect(branches.first.wilayaCode, equals(31));

      // 3. Vehicle
      await db.into(db.vehicleTable).insert(
            VehicleTableCompanion.insert(
              id: 'veh_01',
              ownerUid: 'uid_amine',
              plate: '12345-116-16',
              make: 'Renault',
              model: 'Clio 4',
              year: 2019,
              insurerId: 'ins_atlas',
              policyNumber: 'POL-9921',
              policyExpiry: now + 86400 * 180,
              verificationStatus: 'unverified',
              isPrimary: const Value(1),
              updatedAt: now,
            ),
          );
      final vehicles = await db.select(db.vehicleTable).get();
      expect(vehicles.length, equals(1));
      expect(vehicles.first.plate, equals('12345-116-16'));

      // 4. SceneSession
      await db.into(db.sceneSessionTable).insert(
            SceneSessionTableCompanion.insert(
              id: 'scene_01',
              ownerUid: 'uid_amine',
              createdAt: now,
              lat: const Value(36.7528),
              lng: const Value(3.0420),
              accuracyM: const Value(4.2),
              status: const Value('open'),
            ),
          );
      final scenes = await db.select(db.sceneSessionTable).get();
      expect(scenes.length, equals(1));

      // 5. Evidence
      await db.into(db.evidenceTable).insert(
            EvidenceTableCompanion.insert(
              id: 'evi_01',
              ownerUid: 'uid_amine',
              vehicleId: const Value('veh_01'),
              sceneId: const Value('scene_01'),
              type: 'plate',
              webpPath: '/data/user/0/com.accitrack.mobile/files/evi_01.webp',
              thumbPath:
                  '/data/user/0/com.accitrack.mobile/files/evi_01_thumb.webp',
              sha256Original:
                  'e3b0c44298fc1c149afbf4c8996fb924'
                  '27ae41e4649b934ca495991b7852b855',
              sha256Webp:
                  'ca978112ca1bbdcafac231b39a23dc4d'
                  'a786eff8147c4e72b9807785afee48bb',
              width: 1600,
              height: 1200,
              sizeBytes: 450000,
              capturedAt: now,
              uploadState: const Value('local'),
              createdAt: now,
            ),
          );
      final evidenceList = await db.select(db.evidenceTable).get();
      expect(evidenceList.length, equals(1));

      // 6. ClaimDraft
      await db.into(db.claimDraftTable).insert(
            ClaimDraftTableCompanion.insert(
              id: 'draft_01',
              ownerUid: 'uid_amine',
              schemaId: 'claim_form_v1',
              schemaVersion: 1,
              vehicleId: const Value('veh_01'),
              clientRequestId: 'req-uuid-001',
              createdAt: now,
              updatedAt: now,
            ),
          );
      final drafts = await db.select(db.claimDraftTable).get();
      expect(drafts.length, equals(1));

      // 7. DraftAnswer
      await db.into(db.draftAnswerTable).insert(
            DraftAnswerTableCompanion.insert(
              draftId: 'draft_01',
              groupKey: const Value(''),
              groupIndex: const Value(0),
              fieldKey: 'circumstances',
              valueJson: '["rear_collision"]',
              updatedAt: now,
            ),
          );
      final answers = await db.select(db.draftAnswerTable).get();
      expect(answers.length, equals(1));
      expect(answers.first.fieldKey, equals('circumstances'));

      // 8. EvidenceLink
      await db.into(db.evidenceLinkTable).insert(
            EvidenceLinkTableCompanion.insert(
              id: 'link_01',
              evidenceId: 'evi_01',
              draftId: const Value('draft_01'),
              slotKey: 'plate_photo',
              attachedAt: now,
            ),
          );
      final links = await db.select(db.evidenceLinkTable).get();
      expect(links.length, equals(1));

      // 9. Outbox
      await db.into(db.outboxTable).insert(
            OutboxTableCompanion.insert(
              id: 'cmd_01',
              type: 'upload_evidence',
              payloadJson: '{"evidenceId":"evi_01"}',
              state: 'pending',
              nextAttemptAt: now + 10,
              idempotencyKey: 'idem_upload_evi_01',
              createdAt: now,
            ),
          );
      final outboxItems = await db.select(db.outboxTable).get();
      expect(outboxItems.length, equals(1));

      // 10. OutboxDependency
      await db.into(db.outboxTable).insert(
            OutboxTableCompanion.insert(
              id: 'cmd_02',
              type: 'submit_claim',
              payloadJson: '{"draftId":"draft_01"}',
              state: 'pending',
              nextAttemptAt: now + 30,
              idempotencyKey: 'idem_submit_draft_01',
              createdAt: now,
            ),
          );
      await db.into(db.outboxDependencyTable).insert(
            OutboxDependencyTableCompanion.insert(
              commandId: 'cmd_02',
              dependsOnId: 'cmd_01',
            ),
          );
      final deps = await db.select(db.outboxDependencyTable).get();
      expect(deps.length, equals(1));

      // 11. KvCache
      await db.into(db.kvCacheTable).insert(
            KvCacheTableCompanion.insert(
              key: 'plans_cache',
              valueJson: '[{"id":"plan_plus"}]',
              fetchedAt: now,
              ttlSeconds: 21600,
            ),
          );
      final cache = await db.select(db.kvCacheTable).get();
      expect(cache.length, equals(1));
      expect(cache.first.key, equals('plans_cache'));
    });

    test(
      'enforces foreign key constraints (PRAGMA foreign_keys = ON)',
      () async {
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

        // Inserting branch with non-existent insurer must fail
        expect(
          () async => db.into(db.branchTable).insert(
                BranchTableCompanion.insert(
                  id: 'br_invalid',
                  insurerId: 'non_existent_insurer',
                  name: 'Invalid Branch',
                  fetchedAt: now,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
      },
    );

    test('enforces UNIQUE(owner_uid, plate) constraint on vehicle', () async {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_atlas',
              name: 'Atlas',
              fetchedAt: now,
            ),
          );

      await db.into(db.vehicleTable).insert(
            VehicleTableCompanion.insert(
              id: 'veh_01',
              ownerUid: 'uid_amine',
              plate: '12345-116-16',
              make: 'Renault',
              model: 'Clio',
              year: 2020,
              insurerId: 'ins_atlas',
              policyNumber: 'P1',
              policyExpiry: now + 86400,
              verificationStatus: 'unverified',
              updatedAt: now,
            ),
          );

      // Inserting duplicate (owner_uid, plate) must throw SqliteException
      expect(
        () async => db.into(db.vehicleTable).insert(
              VehicleTableCompanion.insert(
                id: 'veh_02',
                ownerUid: 'uid_amine',
                plate: '12345-116-16',
                make: 'Peugeot',
                model: '208',
                year: 2021,
                insurerId: 'ins_atlas',
                policyNumber: 'P2',
                policyExpiry: now + 86400,
                verificationStatus: 'unverified',
                updatedAt: now,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test(
      'enforces CHECK constraints on year and verification_status',
      () async {
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

        await db.into(db.insurerTable).insert(
              InsurerTableCompanion.insert(
                id: 'ins_atlas',
                name: 'Atlas',
                fetchedAt: now,
              ),
            );

        // Year out of range (1970 < 1980) must fail
        expect(
          () async => db.into(db.vehicleTable).insert(
                VehicleTableCompanion.insert(
                  id: 'veh_old',
                  ownerUid: 'uid_amine',
                  plate: '00001-116-16',
                  make: 'Classic',
                  model: 'Model',
                  year: 1970,
                  insurerId: 'ins_atlas',
                  policyNumber: 'P1',
                  policyExpiry: now + 86400,
                  verificationStatus: 'unverified',
                  updatedAt: now,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );

        // Invalid verification_status must fail
        expect(
          () async => db.into(db.vehicleTable).insert(
                VehicleTableCompanion.insert(
                  id: 'veh_bad_status',
                  ownerUid: 'uid_amine',
                  plate: '00002-116-16',
                  make: 'Car',
                  model: 'Model',
                  year: 2022,
                  insurerId: 'ins_atlas',
                  policyNumber: 'P2',
                  policyExpiry: now + 86400,
                  verificationStatus: 'approved_invalid',
                  updatedAt: now,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
      },
    );

    test('cascades delete from insurer to branches', () async {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins_to_delete',
              name: 'Atlas Delete',
              fetchedAt: now,
            ),
          );

      await db.into(db.branchTable).insert(
            BranchTableCompanion.insert(
              id: 'br_to_cascade',
              insurerId: 'ins_to_delete',
              name: 'Branch Cascade',
              fetchedAt: now,
            ),
          );

      expect((await db.select(db.branchTable).get()).length, equals(1));

      // Delete insurer
      await (db.delete(db.insurerTable)
            ..where((t) => t.id.equals('ins_to_delete')))
          .go();

      // Branch must be cascade deleted
      expect((await db.select(db.branchTable).get()).length, equals(0));
    });

    test('enforces uq_evidence_link unique index', () async {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await db.into(db.insurerTable).insert(
            InsurerTableCompanion.insert(
              id: 'ins1',
              name: 'Atlas',
              fetchedAt: now,
            ),
          );
      await db.into(db.vehicleTable).insert(
            VehicleTableCompanion.insert(
              id: 'v1',
              ownerUid: 'u1',
              plate: '11111-116-16',
              make: 'Renault',
              model: 'Symbol',
              year: 2020,
              insurerId: 'ins1',
              policyNumber: 'P1',
              policyExpiry: now + 1000,
              verificationStatus: 'unverified',
              updatedAt: now,
            ),
          );
      await db.into(db.claimDraftTable).insert(
            ClaimDraftTableCompanion.insert(
              id: 'd1',
              ownerUid: 'u1',
              schemaId: 's1',
              schemaVersion: 1,
              clientRequestId: 'req1',
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db.into(db.evidenceTable).insert(
            EvidenceTableCompanion.insert(
              id: 'e1',
              ownerUid: 'u1',
              type: 'scene',
              webpPath: '/p',
              thumbPath: '/tp',
              sha256Original: 'hash1',
              sha256Webp: 'hash2',
              width: 100,
              height: 100,
              sizeBytes: 1000,
              capturedAt: now,
              createdAt: now,
            ),
          );

      await db.into(db.evidenceLinkTable).insert(
            EvidenceLinkTableCompanion.insert(
              id: 'link1',
              evidenceId: 'e1',
              draftId: const Value('d1'),
              slotKey: 'slot_a',
              attachedAt: now,
            ),
          );

      // Duplicate link for same evidence_id, slot_key and draft_id must fail
      expect(
        () async => db.into(db.evidenceLinkTable).insert(
              EvidenceLinkTableCompanion.insert(
                id: 'link2',
                evidenceId: 'e1',
                draftId: const Value('d1'),
                slotKey: 'slot_a',
                attachedAt: now,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
