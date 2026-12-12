import 'package:drift/drift.dart';

@DataClassName('InsurerEntry')
class InsurerTable extends Table {
  @override
  String get tableName => 'insurer';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get supportPhone => text().named('support_phone').nullable()();
  IntColumn get declarationDeadlineDays => integer()
      .named('declaration_deadline_days')
      .withDefault(const Constant(7))();
  IntColumn get fetchedAt => integer().named('fetched_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BranchEntry')
@TableIndex(name: 'idx_branch_insurer', columns: {#insurerId})
class BranchTable extends Table {
  @override
  String get tableName => 'branch';

  TextColumn get id => text()();
  TextColumn get insurerId => text()
      .named('insurer_id')
      .references(InsurerTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get address => text().nullable()();
  IntColumn get wilayaCode => integer().named('wilaya_code').nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get hoursText => text().named('hours_text').nullable()();
  IntColumn get fetchedAt => integer().named('fetched_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('VehicleEntry')
@TableIndex(name: 'idx_vehicle_owner', columns: {#ownerUid})
class VehicleTable extends Table {
  @override
  String get tableName => 'vehicle';

  TextColumn get id => text()();
  TextColumn get ownerUid => text().named('owner_uid')();
  TextColumn get plate => text()();
  TextColumn get make => text()();
  TextColumn get model => text()();
  IntColumn get year => integer()
      .customConstraint('NOT NULL CHECK (year BETWEEN 1980 AND 2100)')();
  TextColumn get insurerId =>
      text().named('insurer_id').references(InsurerTable, #id)();
  TextColumn get policyNumber => text().named('policy_number')();
  IntColumn get policyExpiry => integer().named('policy_expiry')();
  TextColumn get verificationStatus => text()
      .named('verification_status')
      .customConstraint(
        'NOT NULL CHECK (verification_status IN '
        "('unverified','verified','rejected'))",
      )();
  IntColumn get isPrimary => integer()
      .named('is_primary')
      .customConstraint('NOT NULL DEFAULT 0 CHECK (is_primary IN (0,1))')();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {ownerUid, plate},
      ];
}

@DataClassName('SceneSessionEntry')
class SceneSessionTable extends Table {
  @override
  String get tableName => 'scene_session';

  TextColumn get id => text()();
  TextColumn get ownerUid => text().named('owner_uid')();
  IntColumn get createdAt => integer().named('created_at')();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  RealColumn get accuracyM => real().named('accuracy_m').nullable()();
  TextColumn get status => text().customConstraint(
        "NOT NULL DEFAULT 'open' CHECK "
        "(status IN ('open','attached','discarded'))",
      )();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EvidenceEntry')
@TableIndex(
  name: 'idx_evidence_owner_type',
  columns: {#ownerUid, #type, #capturedAt},
)
@TableIndex(name: 'idx_evidence_vehicle', columns: {#vehicleId})
@TableIndex(name: 'idx_evidence_upload', columns: {#uploadState})
class EvidenceTable extends Table {
  @override
  String get tableName => 'evidence';

  TextColumn get id => text()();
  TextColumn get ownerUid => text().named('owner_uid')();
  TextColumn get vehicleId => text()
      .named('vehicle_id')
      .nullable()
      .references(VehicleTable, #id, onDelete: KeyAction.setNull)();
  TextColumn get sceneId => text()
      .named('scene_id')
      .nullable()
      .references(SceneSessionTable, #id, onDelete: KeyAction.setNull)();
  TextColumn get type => text().customConstraint(
        "NOT NULL CHECK (type IN ('scene','plate','damage','constat',"
        " 'other_party','document','other'))",
      )();
  TextColumn get webpPath => text().named('webp_path')();
  TextColumn get thumbPath => text().named('thumb_path')();
  TextColumn get sha256Original => text().named('sha256_original')();
  TextColumn get sha256Webp => text().named('sha256_webp')();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get sizeBytes => integer().named('size_bytes')();
  IntColumn get capturedAt => integer().named('captured_at')();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  RealColumn get accuracyM => real().named('accuracy_m').nullable()();
  TextColumn get uploadState => text().named('upload_state').customConstraint(
        'NOT NULL DEFAULT '
        "'local' CHECK (upload_state IN "
        "('local','uploading','uploaded','failed'))",
      )();
  TextColumn get stagingPath => text().named('staging_path').nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ClaimDraftEntry')
@TableIndex(
  name: 'idx_draft_owner_status',
  columns: {#ownerUid, #status, #updatedAt},
)
class ClaimDraftTable extends Table {
  @override
  String get tableName => 'claim_draft';

  TextColumn get id => text()();
  TextColumn get ownerUid => text().named('owner_uid')();
  TextColumn get schemaId => text().named('schema_id')();
  IntColumn get schemaVersion => integer().named('schema_version')();
  TextColumn get vehicleId => text()
      .named('vehicle_id')
      .nullable()
      .references(VehicleTable, #id, onDelete: KeyAction.setNull)();
  IntColumn get currentStep =>
      integer().named('current_step').withDefault(const Constant(1))();
  TextColumn get status => text().customConstraint(
        "NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','queued','sent'))",
      )();
  TextColumn get clientRequestId =>
      text().named('client_request_id').unique()();
  TextColumn get serverClaimId => text().named('server_claim_id').nullable()();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DraftAnswerEntry')
class DraftAnswerTable extends Table {
  @override
  String get tableName => 'draft_answer';

  TextColumn get draftId => text()
      .named('draft_id')
      .references(ClaimDraftTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get groupKey =>
      text().named('group_key').withDefault(const Constant(''))();
  IntColumn get groupIndex =>
      integer().named('group_index').withDefault(const Constant(0))();
  TextColumn get fieldKey => text().named('field_key')();
  TextColumn get valueJson => text().named('value_json')();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column> get primaryKey => {draftId, groupKey, groupIndex, fieldKey};
}

@DataClassName('EvidenceLinkEntry')
@TableIndex(name: 'idx_link_draft', columns: {#draftId})
@TableIndex(name: 'idx_link_claim', columns: {#claimId})
class EvidenceLinkTable extends Table {
  @override
  String get tableName => 'evidence_link';

  TextColumn get id => text()();
  TextColumn get evidenceId => text()
      .named('evidence_id')
      .references(EvidenceTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get draftId => text()
      .named('draft_id')
      .nullable()
      .references(ClaimDraftTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get claimId => text().named('claim_id').nullable()();
  TextColumn get slotKey => text().named('slot_key')();
  IntColumn get addedLater => integer()
      .named('added_later')
      .customConstraint('NOT NULL DEFAULT 0 CHECK (added_later IN (0,1))')();
  IntColumn get attachedAt => integer().named('attached_at')();

  @override
  List<String> get customConstraints => [
        'CHECK (draft_id IS NOT NULL OR claim_id IS NOT NULL)',
      ];

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OutboxEntry')
@TableIndex(name: 'idx_outbox_ready', columns: {#state, #nextAttemptAt})
class OutboxTable extends Table {
  @override
  String get tableName => 'outbox';

  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get payloadJson => text().named('payload_json')();
  TextColumn get state => text().customConstraint(
        "NOT NULL CHECK (state IN ('pending','running','done','failed'))",
      )();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get nextAttemptAt => integer().named('next_attempt_at')();
  TextColumn get lastError => text().named('last_error').nullable()();
  TextColumn get idempotencyKey =>
      text().named('idempotency_key').unique()();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OutboxDependencyEntry')
class OutboxDependencyTable extends Table {
  @override
  String get tableName => 'outbox_dependency';

  @ReferenceName('dependencyCommands')
  TextColumn get commandId => text()
      .named('command_id')
      .references(OutboxTable, #id, onDelete: KeyAction.cascade)();

  @ReferenceName('dependsOnCommands')
  TextColumn get dependsOnId => text()
      .named('depends_on_id')
      .references(OutboxTable, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {commandId, dependsOnId};
}

@DataClassName('KvCacheEntry')
class KvCacheTable extends Table {
  @override
  String get tableName => 'kv_cache';

  TextColumn get key => text()();
  TextColumn get valueJson => text().named('value_json')();
  IntColumn get fetchedAt => integer().named('fetched_at')();
  IntColumn get ttlSeconds => integer().named('ttl_seconds')();

  @override
  Set<Column> get primaryKey => {key};
}
