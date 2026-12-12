import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:drift/drift.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/domain/repositories/claims_repository.dart';

final class HybridClaimsRepository implements ClaimsRepository {
  HybridClaimsRepository({
    required AppDatabase db,
    required KvCacheStore kvCache,
    required String ownerUid,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    Clock clock = const SystemClock(),
  })  : _db = db,
        _kvCache = kvCache,
        _ownerUid = ownerUid,
        _firestore = firestore,
        _functions = functions,
        _clock = clock;

  final AppDatabase _db;
  final KvCacheStore _kvCache;
  final String _ownerUid;
  final FirebaseFirestore? _firestore;
  final FirebaseFunctions? _functions;
  final Clock _clock;

  static const String _functionsRegion = 'africa-south1';

  @override
  Future<Result<List<ClaimSummary>>> getClaims({
    String? driverUid,
    ClaimStatus? status,
  }) async {
    final targetUid = (driverUid ?? _ownerUid).trim();
    final byId = <String, ClaimSummary>{};

    if (_firestore != null && targetUid.isNotEmpty) {
      try {
        final snap = await _firestore
            .collection('claims')
            .where('driverUid', isEqualTo: targetUid)
            .orderBy('submittedAt', descending: true)
            .limit(25)
            .get();
        for (final doc in snap.docs) {
          final parsed = _fromFirestoreDoc(doc.id, doc.data());
          byId[parsed.id] = parsed;
        }
      } catch (_) {

      }
    }

    try {
      await _mergeLocalSentClaims(targetUid, byId);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }

    var results = byId.values.toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    if (status != null) {
      results = results.where((c) => c.status == status).toList();
    }
    return Ok(List<ClaimSummary>.unmodifiable(results));
  }

  @override
  Stream<List<ClaimSummary>> watchDriverClaims({
    required String driverUid,
    int limit = 25,
  }) {
    final targetUid =
        driverUid.trim().isNotEmpty ? driverUid.trim() : _ownerUid;
    final firestore = _firestore;
    if (firestore == null || targetUid.isEmpty) {
      return Stream.fromFuture(_loadLocalSentClaimsList(targetUid));
    }

    final query = firestore
        .collection('claims')
        .where('driverUid', isEqualTo: targetUid)
        .orderBy('submittedAt', descending: true)
        .limit(limit);

    return query.snapshots().asyncMap((snap) async {
      final byId = <String, ClaimSummary>{};
      for (final doc in snap.docs) {
        final parsed = _fromFirestoreDoc(doc.id, doc.data());
        byId[parsed.id] = parsed;
      }
      try {
        await _mergeLocalSentClaims(targetUid, byId);
      } catch (_) {}
      final list = byId.values.toList()
        ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      return List<ClaimSummary>.unmodifiable(list);
    }).transform(
      StreamTransformer<List<ClaimSummary>, List<ClaimSummary>>.fromHandlers(
        handleData: (data, sink) => sink.add(data),
        handleError: (_, __, sink) async {
          final fallback = await _loadLocalSentClaimsList(targetUid);
          sink.add(fallback);
        },
      ),
    );
  }

  @override
  Future<Result<ClaimsPage>> fetchDriverClaimsPage({
    required String driverUid,
    Object? cursor,
    int limit = 25,
  }) async {
    final targetUid =
        driverUid.trim().isNotEmpty ? driverUid.trim() : _ownerUid;
    final firestore = _firestore;
    if (firestore == null || targetUid.isEmpty) {
      final local = await _loadLocalSentClaimsList(targetUid);
      return Ok(ClaimsPage(items: local, hasMore: false));
    }

    try {
      var query = firestore
          .collection('claims')
          .where('driverUid', isEqualTo: targetUid)
          .orderBy('submittedAt', descending: true)
          .limit(limit);
      if (cursor is DocumentSnapshot<Map<String, dynamic>>) {
        query = query.startAfterDocument(cursor);
      }
      final snap = await query.get();
      final items = snap.docs
          .map((doc) => _fromFirestoreDoc(doc.id, doc.data()))
          .toList(growable: false);
      return Ok(
        ClaimsPage(
          items: items,
          hasMore: snap.docs.length >= limit,
          nextCursor: snap.docs.isNotEmpty ? snap.docs.last : null,
          isFromCache: snap.metadata.isFromCache,
        ),
      );
    } on FirebaseException catch (e) {
      return Err(NetworkFailure(cause: e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<ClaimDetailBundle>> loadClaimDetailParallel(
    String claimId,
  ) async {
    final firestore = _firestore;
    if (firestore == null) {
      final fallback = await getClaimById(claimId);
      return fallback.map((c) => ClaimDetailBundle(claim: c));
    }

    try {
      final claimRef = firestore.collection('claims').doc(claimId);

      final results = await Future.wait<Object?>([
        claimRef.get(),
        claimRef.collection('events').orderBy('at', descending: false).get(),
        claimRef
            .collection('evidence')
            .orderBy('uploadedAt', descending: false)
            .get(),
        claimRef.collection('sections').doc('answers').get(),
      ]);

      final claimSnap = results[0]! as DocumentSnapshot<Map<String, dynamic>>;
      if (!claimSnap.exists || claimSnap.data() == null) {
        final localFallback = await getClaimById(claimId);
        return switch (localFallback) {
          Ok(:final value) => Ok(ClaimDetailBundle(claim: value)),
          Err(:final failure) => Err(failure),
        };
      }

      final claim = _fromFirestoreDoc(claimSnap.id, claimSnap.data()!);
      final eventsSnap = results[1]! as QuerySnapshot<Map<String, dynamic>>;
      final evidenceSnap = results[2]! as QuerySnapshot<Map<String, dynamic>>;
      final answersSnap = results[3]! as DocumentSnapshot<Map<String, dynamic>>;

      final events = eventsSnap.docs
          .map((d) => _eventFromDoc(d.id, d.data(), claim.submittedAt))
          .toList(growable: false);
      final evidence = evidenceSnap.docs
          .map((d) => _evidenceFromDoc(d.id, d.data(), claim.submittedAt))
          .toList(growable: false);
      final answers = answersSnap.exists && answersSnap.data() != null
          ? _answersFromDoc(answersSnap.data()!)
          : null;

      return Ok(
        ClaimDetailBundle(
          claim: claim,
          events: events,
          evidence: evidence,
          answers: answers,
        ),
      );
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable') {
        final localFallback = await getClaimById(claimId);
        if (localFallback is Ok<ClaimSummary>) {
          return Ok(ClaimDetailBundle(claim: localFallback.value));
        }
        return Err(NetworkFailure(cause: e));
      }
      if (e.code == 'permission-denied') {
        return const Err(PermissionFailure());
      }
      return Err(UnknownFailure(cause: e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<ClaimSummary>> getClaimById(String id) async {
    if (_firestore != null) {
      try {
        final doc = await _firestore.collection('claims').doc(id).get();
        if (doc.exists && doc.data() != null) {
          return Ok(_fromFirestoreDoc(doc.id, doc.data()!));
        }
      } catch (_) {}
    }
    final allRes = await getClaims();
    return allRes.when(
      ok: (list) {
        final match = list.where((c) => c.id == id).firstOrNull;
        if (match == null) {
          return const Err<ClaimSummary>(NotFoundFailure());
        }
        return Ok(match);
      },
      err: Err.new,
    );
  }

  @override
  Future<Result<List<ClaimSummary>>> getActiveClaims({
    String? driverUid,
  }) async {
    final allRes = await getClaims(driverUid: driverUid);
    return allRes.map(
      (list) => list.where((c) {
        return c.status == ClaimStatus.submitted ||
            c.status == ClaimStatus.awaitingReview ||
            c.status == ClaimStatus.underReview ||
            c.status == ClaimStatus.requiresInfo;
      }).toList(),
    );
  }

  @override
  Future<Result<ClaimSummary>> saveClaim(ClaimSummary claim) async {
    return Ok(claim);
  }

  @override
  Future<Result<void>> withdrawClaim({
    required String claimId,
    String? reason,
  }) async {
    try {
      final functions = _functions ??
          FirebaseFunctions.instanceFor(region: _functionsRegion);
      final callable = functions.httpsCallable('withdrawClaim');
      await callable.call<dynamic>(<String, dynamic>{
        'claimId': claimId,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      });
      return const Ok(null);
    } on FirebaseFunctionsException catch (e) {
      return Err(
        switch (e.code) {
          'unauthenticated' => const UnauthenticatedFailure(),
          'permission-denied' => const PermissionFailure(),
          'not-found' => const NotFoundFailure(),
          'failed-precondition' => IllegalTransitionFailure(cause: e),
          'resource-exhausted' =>
            RateLimitedFailure(const Duration(seconds: 60), cause: e),
          'unavailable' => NetworkFailure(cause: e),
          _ => UnknownFailure(message: e.message, cause: e),
        },
      );
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  Future<List<ClaimSummary>> _loadLocalSentClaimsList(String targetUid) async {
    final byId = <String, ClaimSummary>{};
    try {
      await _mergeLocalSentClaims(targetUid, byId);
    } catch (_) {}
    final list = byId.values.toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return List<ClaimSummary>.unmodifiable(list);
  }

  Future<void> _mergeLocalSentClaims(
    String targetUid,
    Map<String, ClaimSummary> byId,
  ) async {
    if (targetUid.isEmpty) return;
    final sentRows = await (_db.select(_db.claimDraftTable)
          ..where(
            (t) => t.ownerUid.equals(targetUid) & t.status.equals('sent'),
          )
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.updatedAt,
                  mode: OrderingMode.desc,
                ),
          ])
          ..limit(25))
        .get();

    for (final row in sentRows) {
      final claimId = row.serverClaimId ?? row.id;
      if (byId.containsKey(claimId)) continue;

      final rawReceipt = await _kvCache.get(
        submissionReceiptCacheKey(row.id),
        allowStale: true,
      );
      SubmittedClaimReceipt? receipt;
      if (rawReceipt != null) {
        try {
          receipt = SubmittedClaimReceipt.fromJson(
            jsonDecode(rawReceipt) as Map<String, dynamic>,
          );
        } catch (_) {}
      }

      final submittedAt = DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt * 1000,
      );
      final deadlineAt = DateTime.tryParse(receipt?.deadlineAtIso ?? '');
      byId[claimId] = ClaimSummary(
        id: claimId,
        claimNumber: receipt?.claimNumber ?? 'QUEUED',
        driverUid: row.ownerUid,
        driverName: 'Driver',
        plateKey: '',
        vehicleLabel: row.vehicleId ?? 'Registered vehicle',
        insurerId: '',
        branchId: '',
        status: ClaimStatus.fromValue(receipt?.status ?? 'submitted'),
        statusUpdatedAt: submittedAt,
        submittedAt: submittedAt,
        deadlineAt: deadlineAt,
        createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt * 1000),
        updatedAt: submittedAt,
      );
    }
  }

  DateTime _parseTs(Object? raw, DateTime fallback) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw) ?? fallback;
    return fallback;
  }

  ClaimSummary _fromFirestoreDoc(String id, Map<String, dynamic> data) {
    final now = _clock.now();
    final submittedAt = _parseTs(data['submittedAt'], now);
    final statusUpdatedAt = _parseTs(data['statusUpdatedAt'], submittedAt);
    final policyVer = data['policyVerification'];
    final pvStatus = policyVer is Map
        ? (policyVer['status']?.toString() ?? 'unverified')
        : 'unverified';

    ClaimInfoRequest? infoRequest;
    final rawInfo = data['infoRequest'];
    if (rawInfo is Map) {
      infoRequest = ClaimInfoRequest(
        status: rawInfo['status']?.toString() ?? 'open',
        itemCount: (rawInfo['itemCount'] as num?)?.toInt() ?? 1,
        requestedAt: _parseTs(rawInfo['requestedAt'], statusUpdatedAt),
        message: rawInfo['message']?.toString() ?? '',
      );
    }

    ClaimDecision? decision;
    final rawDec = data['decision'];
    if (rawDec is Map) {
      decision = ClaimDecision(
        type: rawDec['type']?.toString() ?? '',
        decidedAt: _parseTs(rawDec['decidedAt'], statusUpdatedAt),
        reasonCode: rawDec['reasonCode']?.toString(),
        note: rawDec['note']?.toString(),
        approvedAmountDzd: (rawDec['approvedAmountDzd'] as num?)?.toInt(),
      );
    }

    ClaimOfficeVisit? officeVisit;
    final rawVisit = data['officeVisit'];
    if (rawVisit is Map) {
      final rawDocs = rawVisit['documents'];
      officeVisit = ClaimOfficeVisit(
        branchId: rawVisit['branchId']?.toString() ?? '',
        windowStart: _parseTs(rawVisit['windowStart'], statusUpdatedAt),
        windowEnd: _parseTs(rawVisit['windowEnd'], statusUpdatedAt),
        documents: rawDocs is List
            ? rawDocs.map((e) => e.toString()).toList(growable: false)
            : const <String>[],
        instructions: rawVisit['instructions']?.toString() ?? '',
        status: rawVisit['status']?.toString() ?? 'scheduled',
      );
    }

    ClaimLastMessage? lastMessage;
    final rawMsg = data['lastMessage'];
    if (rawMsg is Map) {
      lastMessage = ClaimLastMessage(
        text: rawMsg['text']?.toString() ?? '',
        senderRole: rawMsg['senderRole']?.toString() ?? 'adjuster',
        at: _parseTs(rawMsg['at'], statusUpdatedAt),
      );
    }

    return ClaimSummary(
      id: id,
      claimNumber: data['claimNumber']?.toString() ?? id,
      driverUid: data['driverUid']?.toString() ?? '',
      driverName: data['driverName']?.toString() ?? '',
      plateKey: data['plateKey']?.toString() ?? '',
      vehicleLabel: data['vehicleLabel']?.toString() ?? '',
      insurerId: data['insurerId']?.toString() ?? '',
      branchId: data['branchId']?.toString() ?? '',
      status: ClaimStatus.fromValue(data['status']?.toString() ?? 'submitted'),
      statusUpdatedAt: statusUpdatedAt,
      accidentAt: data['accidentAt'] != null
          ? _parseTs(data['accidentAt'], submittedAt)
          : null,
      submittedAt: submittedAt,
      deadlineAt: data['deadlineAt'] != null
          ? _parseTs(data['deadlineAt'], submittedAt)
          : null,
      declaredLate: data['declaredLate'] == true,
      hasInjuries: data['hasInjuries'] as bool?,
      evidenceCount: (data['evidenceCount'] as num?)?.toInt() ?? 0,
      addedLaterCount: (data['addedLaterCount'] as num?)?.toInt() ?? 0,
      policyVerificationStatus: pvStatus,
      assignedAdjusterName: data['assignedAdjusterName']?.toString(),
      infoRequest: infoRequest,
      decision: decision,
      officeVisit: officeVisit,
      lastMessage: lastMessage,
      unreadForDriver: (data['unreadForDriver'] as num?)?.toInt() ?? 0,
      createdAt: _parseTs(data['createdAt'], submittedAt),
      updatedAt: _parseTs(data['updatedAt'], submittedAt),
    );
  }

  ClaimEvent _eventFromDoc(
    String id,
    Map<String, dynamic> data,
    DateTime fallback,
  ) {
    final rawPayload = data['payload'];
    final payload = rawPayload is Map
        ? rawPayload.map((k, v) => MapEntry(k.toString(), v as Object?))
        : const <String, Object?>{};
    return ClaimEvent(
      id: id,
      type: data['type']?.toString() ?? 'unknown',
      actorUid: data['actorUid']?.toString() ?? '',
      actorRole: data['actorRole']?.toString() ?? 'system',
      from: data['from']?.toString(),
      to: data['to']?.toString(),
      payload: payload,
      at: _parseTs(data['at'], fallback),
    );
  }

  ClaimEvidenceItem _evidenceFromDoc(
    String id,
    Map<String, dynamic> data,
    DateTime fallback,
  ) {
    final rawGps = data['gps'];
    Map<String, double>? gps;
    if (rawGps is Map) {
      final lat = (rawGps['lat'] as num?)?.toDouble();
      final lng = (rawGps['lng'] as num?)?.toDouble();
      final acc = (rawGps['accuracyM'] as num?)?.toDouble();
      if (lat != null && lng != null) {
        gps = <String, double>{
          'lat': lat,
          'lng': lng,
          if (acc != null) 'accuracyM': acc,
        };
      }
    }
    final integrity = data['integrity'];
    final integrityStatus = integrity is Map
        ? (integrity['status']?.toString() ?? 'pending')
        : 'pending';

    return ClaimEvidenceItem(
      id: id,
      slotKey: data['slotKey']?.toString() ?? 'other',
      kind: data['kind']?.toString() ?? 'photo',
      type: data['type']?.toString() ?? 'other',
      storagePath: data['storagePath']?.toString() ?? '',
      thumbPath: data['thumbPath']?.toString() ?? '',
      sha256: data['sha256']?.toString() ?? '',
      originalSha256: data['originalSha256']?.toString() ?? '',
      width: (data['width'] as num?)?.toInt() ?? 0,
      height: (data['height'] as num?)?.toInt() ?? 0,
      sizeBytes: (data['sizeBytes'] as num?)?.toInt() ?? 0,
      capturedAt: _parseTs(data['capturedAt'], fallback),
      uploadedAt: _parseTs(data['uploadedAt'], fallback),
      gps: gps,
      addedLater: data['addedLater'] == true,
      integrityStatus: integrityStatus,
    );
  }

  ClaimAnswersBundle _answersFromDoc(Map<String, dynamic> data) {
    final rawAnswers = data['answers'];
    final answers = rawAnswers is Map
        ? rawAnswers.map((k, v) => MapEntry(k.toString(), v as Object?))
        : const <String, Object?>{};

    final rawGroups = data['groups'];
    final groups = <String, List<Map<String, Object?>>>{};
    if (rawGroups is Map) {
      for (final entry in rawGroups.entries) {
        final val = entry.value;
        if (val is List) {
          groups[entry.key.toString()] = [
            for (final item in val)
              if (item is Map)
                item.map((k, v) => MapEntry(k.toString(), v as Object?)),
          ];
        }
      }
    }

    final rawVehicle = data['vehicleSnapshot'];
    final vehicleSnapshot = rawVehicle is Map
        ? rawVehicle.map((k, v) => MapEntry(k.toString(), v as Object?))
        : const <String, Object?>{};

    return ClaimAnswersBundle(
      answers: answers,
      groups: groups,
      vehicleSnapshot: vehicleSnapshot,
      notes: data['notes']?.toString(),
    );
  }
}
