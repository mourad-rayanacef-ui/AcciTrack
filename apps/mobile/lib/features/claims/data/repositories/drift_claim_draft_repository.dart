import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/repositories/claim_draft_repository.dart';

final class DriftClaimDraftRepository implements ClaimDraftRepository {
  DriftClaimDraftRepository({
    required AppDatabase db,
    Clock clock = const SystemClock(),
  })  : _db = db,
        _clock = clock;

  final AppDatabase _db;
  final Clock _clock;

  static const int _draftLimit = 100;

  @override
  Stream<List<ClaimDraft>> watchDrafts({required String ownerUid}) {
    return _watchByStatus(ownerUid: ownerUid, status: 'draft');
  }

  @override
  Stream<List<ClaimDraft>> watchQueuedDrafts({required String ownerUid}) {
    return _watchByStatus(ownerUid: ownerUid, status: 'queued');
  }

  Stream<List<ClaimDraft>> _watchByStatus({
    required String ownerUid,
    required String status,
  }) {
    final query = (_db.select(_db.claimDraftTable)
          ..where(
            (t) => t.ownerUid.equals(ownerUid) & t.status.equals(status),
          )
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.updatedAt,
                  mode: OrderingMode.desc,
                ),
          ])
          ..limit(_draftLimit));

    return query.watch().asyncMap((rows) async {
      final results = <ClaimDraft>[];
      for (final row in rows) {
        results.add(await _hydrateDraft(row));
      }
      return List<ClaimDraft>.unmodifiable(results);
    });
  }

  @override
  Future<Result<List<ClaimDraft>>> getDrafts({required String ownerUid}) async {
    try {
      final rows = await (_db.select(_db.claimDraftTable)
            ..where(
              (t) => t.ownerUid.equals(ownerUid) & t.status.equals('draft'),
            )
            ..orderBy([
              (t) => OrderingTerm(
                    expression: t.updatedAt,
                    mode: OrderingMode.desc,
                  ),
            ])
            ..limit(_draftLimit))
          .get();

      final drafts = <ClaimDraft>[];
      for (final row in rows) {
        drafts.add(await _hydrateDraft(row));
      }
      return Ok(List<ClaimDraft>.unmodifiable(drafts));
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<ClaimDraft?>> getDraftById(String draftId) async {
    try {
      final row = await (_db.select(_db.claimDraftTable)
            ..where((t) => t.id.equals(draftId))
            ..limit(1))
          .getSingleOrNull();
      if (row == null) return const Ok(null);
      return Ok(await _hydrateDraft(row));
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<ClaimDraft>> saveDraft(ClaimDraft draft) async {
    try {
      final now = _clock.now();
      final nowSec = now.millisecondsSinceEpoch ~/ 1000;
      final createdSec = draft.createdAt.millisecondsSinceEpoch ~/ 1000;
      final resolvedVehicleId = await _resolveExistingVehicleId(
        draft.vehicleId ?? draft.answers['vehicle']?.toString(),
      );

      await _db.transaction(() async {
        final existing = await (_db.select(_db.claimDraftTable)
              ..where((t) => t.id.equals(draft.id))
              ..limit(1))
            .getSingleOrNull();

        final clientRequestId =
            existing?.clientRequestId ?? draft.clientRequestId;

        await _db.into(_db.claimDraftTable).insertOnConflictUpdate(
              ClaimDraftTableCompanion.insert(
                id: draft.id,
                ownerUid: draft.driverUid,
                schemaId: draft.schemaId,
                schemaVersion: draft.schemaVersion,
                vehicleId: Value(resolvedVehicleId),
                currentStep: Value(draft.currentStep),
                status: Value(draft.status),
                clientRequestId: clientRequestId,
                serverClaimId: Value(draft.serverClaimId),
                createdAt: existing?.createdAt ?? createdSec,
                updatedAt: nowSec,
              ),
            );

        await (_db.delete(_db.draftAnswerTable)
              ..where((t) => t.draftId.equals(draft.id)))
            .go();

        final companions = <DraftAnswerTableCompanion>[];

        for (final entry in draft.answers.entries) {
          if (entry.value == null) continue;
          companions.add(
            DraftAnswerTableCompanion.insert(
              draftId: draft.id,
              groupKey: const Value(''),
              groupIndex: const Value(0),
              fieldKey: entry.key,
              valueJson: jsonEncode(entry.value),
              updatedAt: nowSec,
            ),
          );
        }

        if (draft.declarationAccepted &&
            !draft.answers.containsKey('declaration_accepted')) {
          companions.add(
            DraftAnswerTableCompanion.insert(
              draftId: draft.id,
              groupKey: const Value(''),
              groupIndex: const Value(0),
              fieldKey: 'declaration_accepted',
              valueJson: jsonEncode(true),
              updatedAt: nowSec,
            ),
          );
        }
        final sigToPersist = draft.signatureData ??
            (draft.signatureStrokes.isNotEmpty
                ? draft.signatureStrokes
                : null);
        if (sigToPersist != null && !draft.answers.containsKey('signature')) {
          companions.add(
            DraftAnswerTableCompanion.insert(
              draftId: draft.id,
              groupKey: const Value(''),
              groupIndex: const Value(0),
              fieldKey: 'signature',
              valueJson: jsonEncode(sigToPersist),
              updatedAt: nowSec,
            ),
          );
        }

        for (final groupEntry in draft.groups.entries) {
          final groupKey = groupEntry.key;
          final items = groupEntry.value;
          for (var i = 0; i < items.length; i++) {
            final rowMap = items[i];
            if (rowMap.isEmpty) {

              companions.add(
                DraftAnswerTableCompanion.insert(
                  draftId: draft.id,
                  groupKey: Value(groupKey),
                  groupIndex: Value(i),
                  fieldKey: '__entry__',
                  valueJson: jsonEncode(true),
                  updatedAt: nowSec,
                ),
              );
              continue;
            }
            for (final fieldEntry in rowMap.entries) {
              if (fieldEntry.value == null) continue;
              companions.add(
                DraftAnswerTableCompanion.insert(
                  draftId: draft.id,
                  groupKey: Value(groupKey),
                  groupIndex: Value(i),
                  fieldKey: fieldEntry.key,
                  valueJson: jsonEncode(fieldEntry.value),
                  updatedAt: nowSec,
                ),
              );
            }
          }
        }

        if (companions.isNotEmpty) {
          await _db.batch((batch) {
            batch.insertAll(_db.draftAnswerTable, companions);
          });
        }
      });

      final saved = draft.copyWith(
        vehicleId: resolvedVehicleId,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(nowSec * 1000),
      );
      return Ok(saved);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> deleteDraft(String draftId) async {
    try {
      await (_db.delete(_db.claimDraftTable)
            ..where((t) => t.id.equals(draftId)))
          .go();
      return const Ok(null);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  Future<String?> _resolveExistingVehicleId(String? candidateId) async {
    if (candidateId == null || candidateId.trim().isEmpty) return null;
    final row = await (_db.select(_db.vehicleTable)
          ..where((t) => t.id.equals(candidateId))
          ..limit(1))
        .getSingleOrNull();
    return row?.id;
  }

  Future<ClaimDraft> _hydrateDraft(ClaimDraftEntry row) async {
    final answerRows = await (_db.select(_db.draftAnswerTable)
          ..where((t) => t.draftId.equals(row.id))
          ..orderBy([
            (t) => OrderingTerm(expression: t.groupKey),
            (t) => OrderingTerm(expression: t.groupIndex),
          ]))
        .get();

    final answers = <String, dynamic>{};
    final groupedByIndex = <String, Map<int, Map<String, dynamic>>>{};
    var declarationAccepted = false;
    var signatureStrokes = const <List<double>>[];
    Map<String, dynamic>? signatureData;

    for (final a in answerRows) {
      final decoded = jsonDecode(a.valueJson);
      if (a.groupKey.isEmpty) {
        if (a.fieldKey == 'declaration_accepted') {
          declarationAccepted = decoded == true;
          answers[a.fieldKey] = decoded;
        } else if (a.fieldKey == 'signature' && decoded is Map) {
          signatureData = Map<String, dynamic>.from(decoded);
          answers[a.fieldKey] = signatureData;
        } else if (a.fieldKey == 'signature' && decoded is List) {
          signatureStrokes = _parseSignatureStrokes(decoded);
          answers[a.fieldKey] = decoded;
        } else {
          answers[a.fieldKey] = decoded;
        }
      } else {
        final byIdx = groupedByIndex.putIfAbsent(
          a.groupKey,
          () => <int, Map<String, dynamic>>{},
        );
        final entry = byIdx.putIfAbsent(
          a.groupIndex,
          () => <String, dynamic>{},
        );
        if (a.fieldKey != '__entry__') {
          entry[a.fieldKey] = decoded;
        }
      }
    }

    final groups = <String, List<Map<String, dynamic>>>{
      for (final g in groupedByIndex.entries)
        g.key: (g.value.keys.toList()..sort())
            .map((idx) => g.value[idx]!)
            .toList(),
    };

    final linkRows = await (_db.select(_db.evidenceLinkTable)
          ..where((t) => t.draftId.equals(row.id))
          ..orderBy([(t) => OrderingTerm(expression: t.attachedAt)]))
        .get();

    final evidenceSlots = <String, List<String>>{};
    for (final link in linkRows) {
      evidenceSlots.putIfAbsent(link.slotKey, () => <String>[]).add(
            link.evidenceId,
          );
    }

    return ClaimDraft(
      id: row.id,
      driverUid: row.ownerUid,
      schemaId: row.schemaId,
      schemaVersion: row.schemaVersion,
      vehicleId: row.vehicleId,
      currentStep: row.currentStep,
      status: row.status,
      clientRequestId: row.clientRequestId,
      serverClaimId: row.serverClaimId,
      answers: answers,
      groups: groups,
      evidenceSlots: evidenceSlots,
      declarationAccepted: declarationAccepted,
      signatureStrokes: signatureStrokes,
      signatureData: signatureData,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt * 1000),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt * 1000),
    );
  }

  static List<List<double>> _parseSignatureStrokes(List<dynamic> raw) {
    final out = <List<double>>[];
    for (final item in raw) {
      if (item is List) {
        out.add(item.whereType<num>().map((n) => n.toDouble()).toList());
      }
    }
    return out;
  }
}
