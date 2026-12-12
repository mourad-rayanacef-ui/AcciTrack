import 'package:drift/drift.dart';
import 'package:mobile/core/database/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    InsurerTable,
    BranchTable,
    VehicleTable,
    SceneSessionTable,
    EvidenceTable,
    ClaimDraftTable,
    DraftAnswerTable,
    EvidenceLinkTable,
    OutboxTable,
    OutboxDependencyTable,
    KvCacheTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();

          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS uq_evidence_link '
            'ON evidence_link(evidence_id, slot_key, '
            "IFNULL(draft_id, ''), IFNULL(claim_id, ''));",
          );
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );
}
