import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:mobile/core/error/error_mapper.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';
import 'package:mobile/features/staff/domain/repositories/staff_claims_repository.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

final class FirebaseStaffClaimsRepository implements StaffClaimsRepository {
  FirebaseStaffClaimsRepository({
    required FirebaseFirestore firestore,
    FirebaseFunctions? functions,
    Clock clock = const SystemClock(),
  })  : _firestore = firestore,
        _functions = functions,
        _clock = clock;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions? _functions;
  final Clock _clock;

  static const String _functionsRegion = 'africa-south1';

  FirebaseFunctions get _effectiveFunctions =>
      _functions ?? FirebaseFunctions.instanceFor(region: _functionsRegion);

  @override
  Future<Result<StaffQueuePage>> fetchQueuePage({
    required String insurerId,
    required StaffQueueTab tab,
    String? adjusterUid,
    String? branchId,
    StaffQueueFilter filter = const StaffQueueFilter(),
    Object? cursor,
    int limit = 25,
  }) async {
    if (insurerId.trim().isEmpty) {
      return const Err(PermissionFailure());
    }
    try {
      var query = _buildQueueQuery(
        insurerId: insurerId.trim(),
        tab: tab,
        adjusterUid: adjusterUid,
        branchId: branchId,
        filter: filter,
      );
      if (cursor is DocumentSnapshot<Map<String, dynamic>>) {
        query = query.startAfterDocument(cursor);
      }
      final snap = await query.limit(limit).get();
      final items = <ClaimSummary>[
        for (final doc in snap.docs) _claimFromDoc(doc.id, doc.data()),
      ];
      final filtered = _applyPostSearchFilters(
        items,
        tab: tab,
        adjusterUid: adjusterUid,
        branchId: branchId,
        filter: filter,
      );
      return Ok(
        StaffQueuePage(
          items: List<ClaimSummary>.unmodifiable(filtered),
          hasMore: snap.docs.length >= limit,
          nextCursor: snap.docs.isNotEmpty ? snap.docs.last : null,
          isFromCache: snap.metadata.isFromCache,
        ),
      );
    } on FirebaseException catch (e) {
      return Err(ErrorMapper.fromException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  Query<Map<String, dynamic>> _buildQueueQuery({
    required String insurerId,
    required StaffQueueTab tab,
    required StaffQueueFilter filter,
    String? adjusterUid,
    String? branchId,
  }) {
    var q = _firestore
        .collection('claims')
        .where('insurerId', isEqualTo: insurerId);

    final rawSearch = filter.searchQuery.trim();
    if (rawSearch.isNotEmpty) {
      final normPlate = VehicleValidators.normalizePlate(rawSearch);
      if (VehicleValidators.storedPlateRegex.hasMatch(normPlate)) {
        return q
            .where('plateKey', isEqualTo: normPlate)
            .orderBy('submittedAt', descending: true);
      }
      return q.where('claimNumber', isEqualTo: rawSearch.toUpperCase());
    }

    final effectiveBranch =
        (filter.branchId != null && filter.branchId!.isNotEmpty)
            ? filter.branchId
            : (tab == StaffQueueTab.newest ? branchId : null);

    if (tab == StaffQueueTab.newest) {
      q = q.where('status', isEqualTo: ClaimStatus.awaitingReview.value);
      if (effectiveBranch != null && effectiveBranch.isNotEmpty) {
        q = q.where('branchId', isEqualTo: effectiveBranch);
      }
      if (filter.fromDate != null) {
        q = q.where(
          'submittedAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(filter.fromDate!),
        );
      }
      if (filter.toDate != null) {
        q = q.where(
          'submittedAt',
          isLessThanOrEqualTo: Timestamp.fromDate(filter.toDate!),
        );
      }
      return q.orderBy('submittedAt', descending: true);
    }

    if (tab == StaffQueueTab.mine) {
      q = q.where('assignedAdjusterUid', isEqualTo: adjusterUid ?? '');
      if (filter.status != null) {
        q = q.where('status', isEqualTo: filter.status!.value);
      }
      if (effectiveBranch != null && effectiveBranch.isNotEmpty) {
        q = q.where('branchId', isEqualTo: effectiveBranch);
      }
      return q.orderBy('statusUpdatedAt', descending: true);
    }

    if (filter.status != null) {
      q = q.where('status', isEqualTo: filter.status!.value);
    }
    if (effectiveBranch != null && effectiveBranch.isNotEmpty) {
      q = q.where('branchId', isEqualTo: effectiveBranch);
    }
    if (filter.fromDate != null) {
      q = q.where(
        'submittedAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(filter.fromDate!),
      );
    }
    if (filter.toDate != null) {
      q = q.where(
        'submittedAt',
        isLessThanOrEqualTo: Timestamp.fromDate(filter.toDate!),
      );
    }
    return q.orderBy('submittedAt', descending: true);
  }

  List<ClaimSummary> _applyPostSearchFilters(
    List<ClaimSummary> items, {
    required StaffQueueTab tab,
    required StaffQueueFilter filter,
    String? adjusterUid,
    String? branchId,
  }) {
    if (filter.searchQuery.trim().isEmpty) return items;
    return items.where((c) {
      if (tab == StaffQueueTab.newest &&
          c.status != ClaimStatus.awaitingReview) {
        return false;
      }
      if (tab == StaffQueueTab.mine && c.assignedAdjusterUid != adjusterUid) {
        return false;
      }
      if (filter.status != null && c.status != filter.status) return false;
      final effectiveBranch = filter.branchId ?? branchId;
      if (tab == StaffQueueTab.newest &&
          effectiveBranch != null &&
          effectiveBranch.isNotEmpty &&
          c.branchId != effectiveBranch) {
        return false;
      }
      if (filter.branchId != null &&
          filter.branchId!.isNotEmpty &&
          c.branchId != filter.branchId) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  @override
  Future<Result<StaffQueueCounts>> fetchQueueCounts({
    required String insurerId,
    required String adjusterUid,
    String? branchId,
  }) async {
    if (insurerId.trim().isEmpty) {
      return const Ok(StaffQueueCounts());
    }
    try {
      final base = _firestore
          .collection('claims')
          .where('insurerId', isEqualTo: insurerId.trim());
      var newQ =
          base.where('status', isEqualTo: ClaimStatus.awaitingReview.value);
      if (branchId != null && branchId.isNotEmpty) {
        newQ = newQ.where('branchId', isEqualTo: branchId);
      }
      final mineQ = base.where('assignedAdjusterUid', isEqualTo: adjusterUid);

      final results = await Future.wait([
        newQ.count().get(),
        mineQ.count().get(),
        base.count().get(),
      ]);
      return Ok(
        StaffQueueCounts(
          newCount: results[0].count ?? 0,
          mineCount: results[1].count ?? 0,
          allCount: results[2].count ?? 0,
        ),
      );
    } on FirebaseException catch (e) {
      return Err(ErrorMapper.fromException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<ClaimDetailBundle>> loadCaseReviewParallel(
    String claimId,
  ) async {
    try {
      final claimRef = _firestore.collection('claims').doc(claimId);
      final claimFut = claimRef.get();
      final answersFut = claimRef.collection('sections').doc('answers').get();
      final evidenceFut =
          claimRef.collection('evidence').orderBy('uploadedAt').get();
      final eventsFut = claimRef.collection('events').orderBy('at').get();
      final infoFut =
          claimRef.collection('infoResponses').orderBy('answeredAt').get();

      final results = await Future.wait<Object?>([
        claimFut,
        answersFut,
        evidenceFut,
        eventsFut,
        infoFut,
      ]);

      final claimSnap = results[0]! as DocumentSnapshot<Map<String, dynamic>>;
      if (!claimSnap.exists || claimSnap.data() == null) {
        return const Err(NotFoundFailure());
      }
      final claim = _claimFromDoc(claimSnap.id, claimSnap.data()!);

      final answersSnap =
          results[1]! as DocumentSnapshot<Map<String, dynamic>>;
      final answers = answersSnap.exists && answersSnap.data() != null
          ? _answersFromDoc(answersSnap.data()!)
          : null;

      final evidenceSnap =
          results[2]! as QuerySnapshot<Map<String, dynamic>>;
      final evidence = [
        for (final doc in evidenceSnap.docs)
          _evidenceFromDoc(doc.id, doc.data(), claim.submittedAt),
      ];

      final eventsSnap = results[3]! as QuerySnapshot<Map<String, dynamic>>;
      final events = [
        for (final doc in eventsSnap.docs)
          _eventFromDoc(doc.id, doc.data(), claim.submittedAt),
      ];

      final infoSnap = results[4]! as QuerySnapshot<Map<String, dynamic>>;
      final infoResponses = [
        for (final doc in infoSnap.docs)
          _infoResponseFromDoc(doc.id, doc.data(), claim.statusUpdatedAt),
      ];

      return Ok(
        ClaimDetailBundle(
          claim: claim,
          events: List<ClaimEvent>.unmodifiable(events),
          evidence: List<ClaimEvidenceItem>.unmodifiable(evidence),
          answers: answers,
          infoResponses:
              List<ClaimInfoResponseItem>.unmodifiable(infoResponses),
        ),
      );
    } on FirebaseException catch (e) {
      return Err(ErrorMapper.fromException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  Future<Result<ClaimSummary>> _callTransition({
    required String claimId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final callable = _effectiveFunctions.httpsCallable('transitionClaim');
      await callable.call<dynamic>(payload);
      final snap = await _firestore.collection('claims').doc(claimId).get();
      if (!snap.exists || snap.data() == null) {
        return const Err(NotFoundFailure());
      }
      return Ok(_claimFromDoc(snap.id, snap.data()!));
    } on FirebaseFunctionsException catch (e) {
      return Err(ErrorMapper.fromException(e));
    } on FirebaseException catch (e) {
      return Err(ErrorMapper.fromException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<ClaimSummary>> assignClaim({
    required String claimId,
    required String adjusterUid,
    required String adjusterName,
  }) {
    return _callTransition(
      claimId: claimId,
      payload: <String, dynamic>{
        'action': 'assign',
        'claimId': claimId,
      },
    );
  }

  @override
  Future<Result<ClaimSummary>> requestInfo({
    required String claimId,
    required List<InfoRequestItemInput> items,
    String? message,
  }) {
    return _callTransition(
      claimId: claimId,
      payload: <String, dynamic>{
        'action': 'requestInfo',
        'claimId': claimId,
        'items': [
          for (final item in items)
            <String, dynamic>{
              'type': item.type.value,
              'label': item.label,
            },
        ],
        if (message != null && message.trim().isNotEmpty)
          'message': message.trim(),
      },
    );
  }

  @override
  Future<Result<ClaimSummary>> rejectClaim({
    required String claimId,
    required String reasonCode,
    required String note,
  }) {
    return _callTransition(
      claimId: claimId,
      payload: <String, dynamic>{
        'action': 'reject',
        'claimId': claimId,
        'reasonCode': reasonCode,
        'note': note.trim(),
      },
    );
  }

  @override
  Future<Result<ClaimSummary>> approveClaim({
    required String claimId,
    required ApproveVisitInput officeVisit,
  }) {
    return _callTransition(
      claimId: claimId,
      payload: <String, dynamic>{
        'action': 'approve',
        'claimId': claimId,
        'officeVisit': <String, dynamic>{
          'branchId': officeVisit.branchId,
          'windowStart': officeVisit.windowStart.toUtc().toIso8601String(),
          'windowEnd': officeVisit.windowEnd.toUtc().toIso8601String(),
          'documents': officeVisit.documents,
          if (officeVisit.instructions != null &&
              officeVisit.instructions!.trim().isNotEmpty)
            'instructions': officeVisit.instructions!.trim(),
        },
        if (officeVisit.approvedAmountDzd != null)
          'approvedAmountDzd': officeVisit.approvedAmountDzd,
      },
    );
  }

  @override
  Future<Result<ClaimSummary>> closeClaim({required String claimId}) {
    return _callTransition(
      claimId: claimId,
      payload: <String, dynamic>{
        'action': 'close',
        'claimId': claimId,
      },
    );
  }

  @override
  Future<Result<String>> verifyPolicy({
    required String claimId,
    required String vehicleId,
    required String result,
    String? note,
  }) async {
    try {
      final callable = _effectiveFunctions.httpsCallable('verifyPolicy');
      final response = await callable.call<dynamic>(<String, dynamic>{
        'claimId': claimId,
        'vehicleId': vehicleId,
        'result': result,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      });
      final data = response.data;
      if (data is Map && data['status'] != null) {
        return Ok(data['status'].toString());
      }
      return Ok(result);
    } on FirebaseFunctionsException catch (e) {
      return Err(ErrorMapper.fromException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<PlateCheckResult>> setPlateCheck({
    required String claimId,
    required String result,
  }) async {
    try {
      final callable = _effectiveFunctions.httpsCallable('setPlateCheck');
      final response = await callable.call<dynamic>(<String, dynamic>{
        'claimId': claimId,
        'result': result,
      });
      final rawData = response.data;
      if (rawData is Map && rawData['plateCheck'] is Map) {
        final pc = Map<dynamic, dynamic>.from(rawData['plateCheck'] as Map);
        return Ok(
          PlateCheckResult(
            result: pc['result']?.toString() ?? result,
            by: pc['by']?.toString(),
            at: DateTime.tryParse(pc['at']?.toString() ?? '') ?? _clock.now(),
          ),
        );
      }
      return Ok(PlateCheckResult(result: result, at: _clock.now()));
    } on FirebaseFunctionsException catch (e) {
      return Err(ErrorMapper.fromException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  ClaimSummary _claimFromDoc(String id, Map<String, dynamic> data) {
    final fallbackNow = _clock.now();
    final submittedAt = _parseTs(data['submittedAt'], fallbackNow);
    final statusUpdatedAt = _parseTs(data['statusUpdatedAt'], submittedAt);

    final rawPv = data['policyVerification'];
    final pvStatus = rawPv is Map
        ? (rawPv['status']?.toString() ?? 'unverified')
        : 'unverified';

    PlateCheckResult? plateCheck;
    final rawPc = data['plateCheck'];
    if (rawPc is Map && rawPc['result'] != null) {
      plateCheck = PlateCheckResult(
        result: rawPc['result'].toString(),
        by: rawPc['by']?.toString(),
        at: rawPc['at'] != null ? _parseTs(rawPc['at'], statusUpdatedAt) : null,
      );
    }

    ClaimInfoRequest? infoRequest;
    final rawInfo = data['infoRequest'];
    if (rawInfo is Map) {
      infoRequest = ClaimInfoRequest(
        status: rawInfo['status']?.toString() ?? 'open',
        itemCount: (rawInfo['itemCount'] as num?)?.toInt() ?? 0,
        requestedAt: _parseTs(rawInfo['requestedAt'], statusUpdatedAt),
        message: rawInfo['message']?.toString() ?? '',
      );
    }

    ClaimDecision? decision;
    final rawDec = data['decision'];
    if (rawDec is Map) {
      decision = ClaimDecision(
        type: rawDec['type']?.toString() ?? 'approved',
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
      driverPhone: data['driverPhone']?.toString(),
      vehicleId: data['vehicleId']?.toString(),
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
      plateCheck: plateCheck,
      assignedAdjusterUid: data['assignedAdjusterUid']?.toString(),
      assignedAdjusterName: data['assignedAdjusterName']?.toString(),
      infoRequest: infoRequest,
      decision: decision,
      officeVisit: officeVisit,
      lastMessage: lastMessage,
      unreadForDriver: (data['unreadForDriver'] as num?)?.toInt() ?? 0,
      unreadForStaff: (data['unreadForStaff'] as num?)?.toInt() ?? 0,
      createdAt: _parseTs(data['createdAt'], submittedAt),
      updatedAt: _parseTs(data['updatedAt'], submittedAt),
    );
  }

  DateTime _parseTs(Object? raw, DateTime fallback) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw) ?? fallback;
    return fallback;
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

  ClaimInfoResponseItem _infoResponseFromDoc(
    String id,
    Map<String, dynamic> data,
    DateTime fallback,
  ) {
    return ClaimInfoResponseItem(
      itemId: id,
      type: data['type']?.toString() ??
          (data['evidenceId'] != null ? 'photo' : 'text'),
      label: data['label']?.toString() ?? id,
      text: data['text']?.toString(),
      evidenceId: data['evidenceId']?.toString(),
      answeredAt: data['answeredAt'] != null
          ? _parseTs(data['answeredAt'], fallback)
          : null,
    );
  }
}
