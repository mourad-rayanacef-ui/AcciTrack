import 'dart:io';

import 'package:drift/drift.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/uuid.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/evidence_link.dart';
import 'package:mobile/features/storage/domain/entities/stored_evidence_record.dart';
import 'package:mobile/features/storage/domain/repositories/storage_repository.dart';

final class DriftEvidenceRepository implements StorageRepository {
  DriftEvidenceRepository({
    required AppDatabase db,
    required String ownerUid,
    Clock clock = const SystemClock(),
  })  : _db = db,
        _ownerUid = ownerUid,
        _clock = clock;

  final AppDatabase _db;
  final String _ownerUid;
  final Clock _clock;

  static const int _queryLimit = 500;

  @override
  Stream<List<StoredEvidenceRecord>> watchEvidenceItems({
    EvidenceType? type,
    String? vehicleId,
  }) {
    final query = _joinedQuery(type: type, vehicleId: vehicleId);
    return query.watch().map(_groupJoinedRows);
  }

  @override
  Future<Result<StoredEvidenceRecord>> getEvidenceRecordById(String id) async {
    try {
      final query = _db.select(_db.evidenceTable).join([
        leftOuterJoin(
          _db.evidenceLinkTable,
          _db.evidenceLinkTable.evidenceId.equalsExp(_db.evidenceTable.id),
        ),
      ])
        ..where(
          _db.evidenceTable.id.equals(id) &
              _db.evidenceTable.ownerUid.equals(_ownerUid),
        );

      final rows = await query.get();
      if (rows.isEmpty) {
        return const Err(NotFoundFailure());
      }
      final grouped = _groupJoinedRows(rows);
      return Ok(grouped.first);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<List<EvidenceItem>>> getEvidenceItems({
    EvidenceType? type,
    String? vehicleId,
  }) async {
    try {
      final query = _db.select(_db.evidenceTable)
        ..where((t) => _predicate(t, type: type, vehicleId: vehicleId))
        ..orderBy([
          (t) => OrderingTerm(
                expression: t.capturedAt,
                mode: OrderingMode.desc,
              ),
          (t) => OrderingTerm(
                expression: t.createdAt,
                mode: OrderingMode.desc,
              ),
        ])
        ..limit(_queryLimit);

      final rows = await query.get();
      return Ok(List.unmodifiable(rows.map(_mapEntryToItem)));
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<EvidenceItem>> getEvidenceItemById(String id) async {
    try {
      final row = await (_db.select(_db.evidenceTable)
            ..where((t) => t.id.equals(id) & t.ownerUid.equals(_ownerUid))
            ..limit(1))
          .getSingleOrNull();
      if (row == null) {
        return const Err(NotFoundFailure());
      }
      return Ok(_mapEntryToItem(row));
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<List<EvidenceLink>>> getEvidenceLinks(String evidenceId) async {
    try {
      final rows = await (_db.select(_db.evidenceLinkTable)
            ..where((t) => t.evidenceId.equals(evidenceId))
            ..orderBy([
              (t) => OrderingTerm(
                    expression: t.attachedAt,
                    mode: OrderingMode.desc,
                  ),
            ]))
          .get();
      return Ok(List.unmodifiable(rows.map(_mapEntryToLink)));
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<EvidenceItem>> addEvidenceItem(EvidenceItem item) async {
    try {
      await _db.into(_db.evidenceTable).insertOnConflictUpdate(
            EvidenceTableCompanion.insert(
              id: item.id,
              ownerUid: item.ownerUid.isNotEmpty ? item.ownerUid : _ownerUid,
              vehicleId: Value(item.vehicleId),
              sceneId: Value(item.sceneId),
              type: item.type.value,
              webpPath: item.webpPath,
              thumbPath: item.thumbPath,
              sha256Original: item.sha256Original,
              sha256Webp: item.sha256Webp,
              width: item.width,
              height: item.height,
              sizeBytes: item.sizeBytes,
              capturedAt: item.capturedAt.millisecondsSinceEpoch ~/ 1000,
              lat: Value(item.lat),
              lng: Value(item.lng),
              accuracyM: Value(item.accuracyM),
              uploadState: Value(item.uploadState.name),
              createdAt: item.createdAt.millisecondsSinceEpoch ~/ 1000,
            ),
          );
      return Ok(item);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> linkEvidence({
    required String evidenceId,
    required String slotKey,
    String? draftId,
    String? claimId,
    bool addedLater = false,
  }) async {
    if (draftId == null && claimId == null) {
      return const Err(
        ValidationFailure({'link': 'draftId or claimId is required'}),
      );
    }
    try {
      final nowSec = _clock.now().millisecondsSinceEpoch ~/ 1000;
      await _db.transaction(() async {
        if (draftId != null) {

          await _db.into(_db.claimDraftTable).insert(
                ClaimDraftTableCompanion.insert(
                  id: draftId,
                  ownerUid: _ownerUid,
                  schemaId: 'claim_default',
                  schemaVersion: 1,
                  status: const Value('draft'),
                  clientRequestId: draftId,
                  createdAt: nowSec,
                  updatedAt: nowSec,
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
        await _db.into(_db.evidenceLinkTable).insert(
              EvidenceLinkTableCompanion.insert(
                id: generateUuidV4(),
                evidenceId: evidenceId,
                draftId: Value(draftId),
                claimId: Value(claimId),
                slotKey: slotKey,
                addedLater: Value(addedLater ? 1 : 0),
                attachedAt: nowSec,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      });
      return const Ok(null);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> unlinkEvidence({
    required String evidenceId,
    required String slotKey,
    String? draftId,
    String? claimId,
  }) async {
    if (draftId == null && claimId == null) {
      return const Err(
        ValidationFailure({'link': 'draftId or claimId is required'}),
      );
    }
    try {
      await (_db.delete(_db.evidenceLinkTable)
            ..where((t) {
              var expr =
                  t.evidenceId.equals(evidenceId) & t.slotKey.equals(slotKey);
              if (draftId != null) {
                expr = expr & t.draftId.equals(draftId);
              } else {
                expr = expr & t.draftId.isNull();
              }
              if (claimId != null) {
                expr = expr & t.claimId.equals(claimId);
              } else {
                expr = expr & t.claimId.isNull();
              }
              return expr;
            }))
          .go();
      return const Ok(null);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> deleteEvidenceItem(String id) async {
    try {
      final existing = await (_db.select(_db.evidenceTable)
            ..where((t) => t.id.equals(id) & t.ownerUid.equals(_ownerUid))
            ..limit(1))
          .getSingleOrNull();
      if (existing == null) {
        return const Err(NotFoundFailure());
      }

      await _db.transaction(() async {
        await (_db.delete(_db.evidenceLinkTable)
              ..where((t) => t.evidenceId.equals(id)))
            .go();
        await (_db.delete(_db.evidenceTable)..where((t) => t.id.equals(id)))
            .go();
      });

      await _deleteFileQuietly(existing.webpPath);
      await _deleteFileQuietly(existing.thumbPath);

      return const Ok(null);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<bool>> isEvidenceUsed(String evidenceId) async {
    try {
      final row = await (_db.select(_db.evidenceLinkTable)
            ..where((t) => t.evidenceId.equals(evidenceId))
            ..limit(1))
          .getSingleOrNull();
      return Ok(row != null);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joinedQuery({
    EvidenceType? type,
    String? vehicleId,
  }) {
    return _db.select(_db.evidenceTable).join([
      leftOuterJoin(
        _db.evidenceLinkTable,
        _db.evidenceLinkTable.evidenceId.equalsExp(_db.evidenceTable.id),
      ),
    ])
      ..where(_predicate(_db.evidenceTable, type: type, vehicleId: vehicleId))
      ..orderBy([
        OrderingTerm(
          expression: _db.evidenceTable.capturedAt,
          mode: OrderingMode.desc,
        ),
        OrderingTerm(
          expression: _db.evidenceTable.createdAt,
          mode: OrderingMode.desc,
        ),
      ])
      ..limit(_queryLimit);
  }

  Expression<bool> _predicate(
    $EvidenceTableTable t, {
    EvidenceType? type,
    String? vehicleId,
  }) {
    var expr = t.ownerUid.equals(_ownerUid);
    if (type != null) {
      expr = expr & t.type.equals(type.value);
    }
    if (vehicleId != null) {
      expr = expr & t.vehicleId.equals(vehicleId);
    }
    return expr;
  }

  List<StoredEvidenceRecord> _groupJoinedRows(List<TypedResult> rows) {
    final byId = <String, EvidenceItem>{};
    final linksById = <String, List<EvidenceLink>>{};

    for (final row in rows) {
      final entry = row.readTable(_db.evidenceTable);
      byId.putIfAbsent(entry.id, () => _mapEntryToItem(entry));
      final linkList = linksById.putIfAbsent(entry.id, () => []);
      final linkEntry = row.readTableOrNull(_db.evidenceLinkTable);
      if (linkEntry != null) {
        linkList.add(_mapEntryToLink(linkEntry));
      }
    }

    return List.unmodifiable([
      for (final id in byId.keys)
        StoredEvidenceRecord(
          item: byId[id]!,
          links: List.unmodifiable(linksById[id] ?? const []),
        ),
    ]);
  }

  static EvidenceItem _mapEntryToItem(EvidenceEntry entry) {
    return EvidenceItem(
      id: entry.id,
      ownerUid: entry.ownerUid,
      vehicleId: entry.vehicleId,
      sceneId: entry.sceneId,
      type: EvidenceType.fromValue(entry.type),
      webpPath: entry.webpPath,
      thumbPath: entry.thumbPath,
      sha256Original: entry.sha256Original,
      sha256Webp: entry.sha256Webp,
      width: entry.width,
      height: entry.height,
      sizeBytes: entry.sizeBytes,
      capturedAt: DateTime.fromMillisecondsSinceEpoch(entry.capturedAt * 1000),
      lat: entry.lat,
      lng: entry.lng,
      accuracyM: entry.accuracyM,
      uploadState: _parseUploadState(entry.uploadState),
      createdAt: DateTime.fromMillisecondsSinceEpoch(entry.createdAt * 1000),
    );
  }

  static EvidenceUploadState _parseUploadState(String raw) {
    return switch (raw) {
      'uploading' => EvidenceUploadState.uploading,
      'uploaded' => EvidenceUploadState.uploaded,
      'failed' => EvidenceUploadState.failed,
      _ => EvidenceUploadState.local,
    };
  }

  static EvidenceLink _mapEntryToLink(EvidenceLinkEntry entry) {
    return EvidenceLink(
      id: entry.id,
      evidenceId: entry.evidenceId,
      slotKey: entry.slotKey,
      draftId: entry.draftId,
      claimId: entry.claimId,
      addedLater: entry.addedLater == 1,
      attachedAt: DateTime.fromMillisecondsSinceEpoch(entry.attachedAt * 1000),
    );
  }

  static Future<void> _deleteFileQuietly(String path) async {
    if (path.isEmpty) return;
    try {
      final file = File(path);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {

    }
  }
}
