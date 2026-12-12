import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/prototype/prototype_registry.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';
import 'package:mobile/features/staff/domain/repositories/staff_claims_repository.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

final class FakeStaffClaimsRepository implements StaffClaimsRepository {
  FakeStaffClaimsRepository({
    Clock clock = const SystemClock(),
    String defaultAdjusterUid = 'usr_adj_01',
    String defaultAdjusterName = 'Samir Mansouri',
  })  : _clock = clock,
        _defaultAdjusterUid = defaultAdjusterUid,
        _defaultAdjusterName = defaultAdjusterName {
    _seedPrototypes();
  }

  final Clock _clock;
  final String _defaultAdjusterUid;
  final String _defaultAdjusterName;

  final PrototypeRegistry<ClaimSummary> _registry = PrototypeRegistry();
  final List<ClaimSummary> _claims = [];
  final Map<String, List<ClaimEvent>> _eventsByClaim = {};
  final Map<String, List<ClaimEvidenceItem>> _evidenceByClaim = {};
  final Map<String, ClaimAnswersBundle> _answersByClaim = {};
  final Map<String, List<ClaimInfoResponseItem>> _infoResponsesByClaim = {};

  void _seedPrototypes() {
    final now = _clock.now();
    final base = ClaimSummary(
      id: 'stf_base',
      claimNumber: 'AT-2026-0100',
      driverUid: 'usr_driver_01',
      driverName: 'Karim Benali',
      driverPhone: '+213 555 12 34 56',
      vehicleId: 'veh_01',
      plateKey: '12345-116-16',
      vehicleLabel: 'Renault Clio 2021',
      insurerId: 'ins_atlas',
      branchId: 'br_atlas_01',
      status: ClaimStatus.awaitingReview,
      statusUpdatedAt: now.subtract(const Duration(minutes: 30)),
      accidentAt: now.subtract(const Duration(hours: 3)),
      submittedAt: now.subtract(const Duration(minutes: 30)),
      deadlineAt: now.add(const Duration(days: 6)),
      hasInjuries: false,
      evidenceCount: 4,
      policyVerificationStatus: 'unverified',
      createdAt: now.subtract(const Duration(minutes: 30)),
      updatedAt: now.subtract(const Duration(minutes: 30)),
    );
    _registry.register('base', base);

    final awaiting = _registry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'stf_clm_awaiting',
        claimNumber: 'AT-2026-0152',
        driverName: 'Lina M.',
        driverPhone: '+213 551 22 33 44',
        vehicleId: 'veh_02',
        plateKey: '48210-118-31',
        vehicleLabel: 'Peugeot 208 2020',
        status: ClaimStatus.awaitingReview,
        statusUpdatedAt: now.subtract(const Duration(minutes: 12)),
        submittedAt: now.subtract(const Duration(minutes: 12)),
        evidenceCount: 4,
      ),
    );

    final answeredInfo = _registry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'stf_clm_answered',
        claimNumber: 'AT-2026-0148',
        driverName: 'Amine Belkacem',
        driverPhone: '+213 555 12 34 56',
        vehicleId: 'veh_01',
        plateKey: '12345-116-16',
        vehicleLabel: 'Renault Clio 2021',
        status: ClaimStatus.underReview,
        statusUpdatedAt: now.subtract(const Duration(minutes: 38)),
        submittedAt: now.subtract(const Duration(hours: 2)),
        assignedAdjusterUid: _defaultAdjusterUid,
        assignedAdjusterName: _defaultAdjusterName,
        addedLaterCount: 1,
        evidenceCount: 7,
        unreadForStaff: 2,
        infoRequest: ClaimInfoRequest(
          status: 'answered',
          itemCount: 2,
          requestedAt: now.subtract(const Duration(hours: 1)),
          message: 'Please confirm the other plate and upload a close-up.',
        ),
      ),
    );

    final withInjuries = _registry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'stf_clm_injury',
        claimNumber: 'AT-2026-0145',
        driverName: 'Yacine R.',
        driverPhone: '+213 661 88 99 00',
        vehicleId: 'veh_03',
        plateKey: '90417-112-19',
        vehicleLabel: 'Hyundai i20 2022',
        branchId: 'br_atlas_02',
        status: ClaimStatus.underReview,
        statusUpdatedAt: now.subtract(const Duration(hours: 1)),
        submittedAt: now.subtract(const Duration(hours: 1)),
        assignedAdjusterUid: _defaultAdjusterUid,
        assignedAdjusterName: _defaultAdjusterName,
        hasInjuries: true,
        evidenceCount: 5,
      ),
    );

    final requiresInfo = _registry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'stf_clm_req_info',
        claimNumber: 'AT-2026-0139',
        driverName: 'Samira K.',
        driverPhone: '+213 770 44 55 66',
        vehicleId: 'veh_04',
        plateKey: '33902-117-16',
        vehicleLabel: 'Dacia Sandero 2021',
        status: ClaimStatus.requiresInfo,
        statusUpdatedAt: now.subtract(const Duration(hours: 3)),
        submittedAt: now.subtract(const Duration(hours: 3)),
        assignedAdjusterUid: _defaultAdjusterUid,
        assignedAdjusterName: _defaultAdjusterName,
        infoRequest: ClaimInfoRequest(
          status: 'open',
          itemCount: 1,
          requestedAt: now.subtract(const Duration(hours: 2)),
          message: 'Front bumper photo was blurry.',
        ),
      ),
    );

    final addedLaterAwaiting = _registry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'stf_clm_added_later',
        claimNumber: 'AT-2026-0150',
        driverName: 'Nadia B.',
        driverPhone: '+213 552 30 40 50',
        vehicleId: 'veh_05',
        plateKey: '21540-116-16',
        vehicleLabel: 'Volkswagen Polo 2019',
        status: ClaimStatus.awaitingReview,
        statusUpdatedAt: now.subtract(const Duration(minutes: 25)),
        submittedAt: now.subtract(const Duration(minutes: 45)),
        addedLaterCount: 2,
        evidenceCount: 5,
      ),
    );

    final approved = _registry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'stf_clm_approved',
        claimNumber: 'AT-2026-0131',
        driverName: 'Karim Benali',
        plateKey: '04567-119-16',
        vehicleLabel: 'Peugeot 208 2019',
        status: ClaimStatus.approved,
        policyVerificationStatus: 'verified',
        statusUpdatedAt: now.subtract(const Duration(days: 1)),
        submittedAt: now.subtract(const Duration(days: 2)),
        assignedAdjusterUid: _defaultAdjusterUid,
        assignedAdjusterName: _defaultAdjusterName,
        decision: ClaimDecision(
          type: 'approved',
          decidedAt: now.subtract(const Duration(days: 1)),
          approvedAmountDzd: 85000,
        ),
        officeVisit: ClaimOfficeVisit(
          branchId: 'br_atlas_01',
          windowStart: now.add(const Duration(days: 2, hours: 9)),
          windowEnd: now.add(const Duration(days: 2, hours: 12)),
          documents: const ['Signed paper constat', 'Driving licence'],
          instructions: 'Please bring the car if you can.',
          status: 'scheduled',
        ),
      ),
    );

    _registry
      ..register('awaiting', awaiting)
      ..register('answered', answeredInfo)
      ..register('injuries', withInjuries)
      ..register('requires_info', requiresInfo)
      ..register('added_later', addedLaterAwaiting)
      ..register('approved', approved);

    _claims.addAll([
      awaiting,
      answeredInfo,
      addedLaterAwaiting,
      withInjuries,
      requiresInfo,
      approved,
    ]);

    for (final c in _claims) {
      _seedDetailsFor(c);
    }
  }

  void _seedDetailsFor(ClaimSummary claim) {
    final baseTime = claim.submittedAt;
    _evidenceByClaim[claim.id] = [
      ClaimEvidenceItem(
        id: 'evi_02',
        slotKey: 'plate_closeup',
        kind: 'photo',
        type: 'plate',
        storagePath: 'claims/${claim.id}/evidence/evi_02.webp',
        thumbPath: 'claims/${claim.id}/evidence/evi_02_thumb.webp',
        sha256: 'a'.padRight(64, '1'),
        originalSha256: 'b'.padRight(64, '1'),
        width: 1600,
        height: 900,
        sizeBytes: 210000,
        capturedAt: baseTime.subtract(const Duration(minutes: 4)),
        uploadedAt: baseTime,
        gps: const {'lat': 36.7538, 'lng': 3.0588, 'accuracyM': 6.0},
        integrityStatus: 'ok',
      ),
      ClaimEvidenceItem(
        id: 'evi_01',
        slotKey: 'scene_photos',
        kind: 'photo',
        type: 'scene',
        storagePath: 'claims/${claim.id}/evidence/evi_01.webp',
        thumbPath: 'claims/${claim.id}/evidence/evi_01_thumb.webp',
        sha256: 'c'.padRight(64, '2'),
        originalSha256: 'd'.padRight(64, '2'),
        width: 1600,
        height: 1200,
        sizeBytes: 345000,
        capturedAt: baseTime.subtract(const Duration(minutes: 3)),
        uploadedAt: baseTime,
        gps: const {'lat': 36.7541, 'lng': 3.0590, 'accuracyM': 6.0},
        integrityStatus: 'ok',
      ),
      ClaimEvidenceItem(
        id: 'evi_09',
        slotKey: 'constat_front',
        kind: 'document',
        type: 'constat',
        storagePath: 'claims/${claim.id}/evidence/evi_09.webp',
        thumbPath: 'claims/${claim.id}/evidence/evi_09_thumb.webp',
        sha256: 'e'.padRight(64, '3'),
        originalSha256: 'f'.padRight(64, '3'),
        width: 1200,
        height: 1600,
        sizeBytes: 280000,
        capturedAt: baseTime.subtract(const Duration(minutes: 2)),
        uploadedAt: baseTime,
        gps: const {'lat': 36.7539, 'lng': 3.0587, 'accuracyM': 8.0},
        integrityStatus: claim.id == 'stf_clm_injury' ? 'mismatch' : 'ok',
      ),
      if (claim.addedLaterCount > 0)
        ClaimEvidenceItem(
          id: 'evi_08',
          slotKey: 'other_driver_papers',
          kind: 'photo',
          type: 'other_party',
          storagePath: 'claims/${claim.id}/evidence/evi_08.webp',
          thumbPath: 'claims/${claim.id}/evidence/evi_08_thumb.webp',
          sha256: '1'.padRight(64, '4'),
          originalSha256: '2'.padRight(64, '4'),
          width: 1600,
          height: 1200,
          sizeBytes: 265000,
          capturedAt: baseTime.add(const Duration(minutes: 15)),
          uploadedAt: baseTime.add(const Duration(minutes: 16)),
          gps: const {'lat': 36.7550, 'lng': 3.0600, 'accuracyM': 12.0},
          addedLater: true,
          integrityStatus: 'ok',
        ),
    ];

    _eventsByClaim[claim.id] = [
      ClaimEvent(
        id: 'evt_${claim.id}_1',
        type: 'claim_submitted',
        actorUid: claim.driverUid,
        actorRole: 'driver',
        to: 'submitted',
        at: baseTime,
      ),
      ClaimEvent(
        id: 'evt_${claim.id}_2',
        type: 'claim_awaiting_review',
        actorUid: 'system',
        actorRole: 'system',
        from: 'submitted',
        to: 'awaiting_review',
        at: baseTime.add(const Duration(seconds: 20)),
      ),
      if (claim.status != ClaimStatus.awaitingReview)
        ClaimEvent(
          id: 'evt_${claim.id}_3',
          type: 'claim_under_review',
          actorUid: _defaultAdjusterUid,
          actorRole: 'adjuster',
          from: 'awaiting_review',
          to: 'under_review',
          at: baseTime.add(const Duration(minutes: 10)),
        ),
    ];

    _answersByClaim[claim.id] = ClaimAnswersBundle(
      answers: <String, Object?>{
        'party_side': 'A',
        'accident_at': (claim.accidentAt ?? baseTime).toIso8601String(),
        'accident_location': const <String, Object?>{
          'lat': 36.7538,
          'lng': 3.0588,
          'address': 'Algiers Centre',
        },
        'insured_name': claim.driverName,
        'insured_phone': claim.driverPhone ?? '+213 555 12 34 56',
        'no_other_vehicle': false,
        'other_make_type': 'Peugeot 208',
        'other_plate': '09876-115-16',
        'injuries': claim.hasInjuries ?? false,
      },
      vehicleSnapshot: <String, Object?>{
        'id': claim.vehicleId ?? 'veh_01',
        'plate': claim.plateKey,
        'make': claim.vehicleLabel,
        'policyNumber': 'POL-2041',
        'policyExpiry':
            baseTime.add(const Duration(days: 110)).toIso8601String(),
      },
      notes: 'The other car reversed into me at the junction. '
          'His plate was partly covered.',
    );

    if (claim.infoRequest?.status == 'answered') {
      _infoResponsesByClaim[claim.id] = [
        ClaimInfoResponseItem(
          itemId: 'item_1',
          type: 'text',
          label: 'Is the other vehicle plate visible in original photos?',
          text: 'Yes, it is partially visible on the left bumper photo.',
          answeredAt: baseTime.add(const Duration(minutes: 55)),
        ),
        ClaimInfoResponseItem(
          itemId: 'item_2',
          type: 'photo',
          label: 'Close-up of the other vehicle plate',
          evidenceId: 'evi_08',
          answeredAt: baseTime.add(const Duration(minutes: 56)),
        ),
      ];
    }
  }

  List<ClaimSummary> _filterClaims({
    required String insurerId,
    required StaffQueueTab tab,
    required StaffQueueFilter filter,
    String? adjusterUid,
    String? branchId,
  }) {
    final q = filter.searchQuery.trim();
    final normPlate = q.isEmpty ? '' : VehicleValidators.normalizePlate(q);
    final qUpper = q.toUpperCase();

    return _claims.where((c) {
      if (insurerId.isNotEmpty && c.insurerId != insurerId) return false;

      if (tab == StaffQueueTab.newest) {
        if (c.status != ClaimStatus.awaitingReview) return false;
        if (branchId != null && branchId.isNotEmpty && c.branchId != branchId) {
          return false;
        }
      } else if (tab == StaffQueueTab.mine) {
        final targetUid = adjusterUid ?? _defaultAdjusterUid;
        if (c.assignedAdjusterUid != targetUid) return false;
      }

      if (filter.status != null && c.status != filter.status) return false;
      if (filter.branchId != null &&
          filter.branchId!.isNotEmpty &&
          c.branchId != filter.branchId) {
        return false;
      }
      if (filter.fromDate != null && c.submittedAt.isBefore(filter.fromDate!)) {
        return false;
      }
      if (filter.toDate != null && c.submittedAt.isAfter(filter.toDate!)) {
        return false;
      }
      if (q.isNotEmpty) {
        final matchClaimNo = c.claimNumber.toUpperCase() == qUpper ||
            c.claimNumber.toUpperCase().contains(qUpper);
        final matchPlate = c.plateKey == normPlate ||
            c.plateKey.contains(q.replaceAll(' ', '-'));
        if (!matchClaimNo && !matchPlate) return false;
      }
      return true;
    }).toList(growable: false)
      ..sort(
        (a, b) => tab == StaffQueueTab.mine
            ? b.statusUpdatedAt.compareTo(a.statusUpdatedAt)
            : b.submittedAt.compareTo(a.submittedAt),
      );
  }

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
    final filtered = _filterClaims(
      insurerId: insurerId,
      tab: tab,
      adjusterUid: adjusterUid,
      branchId: branchId,
      filter: filter,
    );
    final start = cursor is int ? cursor : 0;
    if (start >= filtered.length) {
      return const Ok(StaffQueuePage(items: [], hasMore: false));
    }
    final end = (start + limit).clamp(0, filtered.length);
    return Ok(
      StaffQueuePage(
        items: filtered.sublist(start, end),
        hasMore: end < filtered.length,
        nextCursor: end < filtered.length ? end : null,
      ),
    );
  }

  @override
  Future<Result<StaffQueueCounts>> fetchQueueCounts({
    required String insurerId,
    required String adjusterUid,
    String? branchId,
  }) async {
    final newList = _filterClaims(
      insurerId: insurerId,
      tab: StaffQueueTab.newest,
      adjusterUid: adjusterUid,
      branchId: branchId,
      filter: const StaffQueueFilter(),
    );
    final mineList = _filterClaims(
      insurerId: insurerId,
      tab: StaffQueueTab.mine,
      adjusterUid: adjusterUid,
      branchId: branchId,
      filter: const StaffQueueFilter(),
    );
    final allList = _filterClaims(
      insurerId: insurerId,
      tab: StaffQueueTab.all,
      adjusterUid: adjusterUid,
      branchId: branchId,
      filter: const StaffQueueFilter(),
    );
    return Ok(
      StaffQueueCounts(
        newCount: newList.length,
        mineCount: mineList.length,
        allCount: allList.length,
      ),
    );
  }

  @override
  Future<Result<ClaimDetailBundle>> loadCaseReviewParallel(
    String claimId,
  ) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx < 0) return const Err(NotFoundFailure());
    return Ok(
      ClaimDetailBundle(
        claim: _claims[idx].clone(),
        events: List.unmodifiable(_eventsByClaim[claimId] ?? const []),
        evidence: List.unmodifiable(_evidenceByClaim[claimId] ?? const []),
        answers: _answersByClaim[claimId],
        infoResponses:
            List.unmodifiable(_infoResponsesByClaim[claimId] ?? const []),
      ),
    );
  }

  @override
  Future<Result<ClaimSummary>> assignClaim({
    required String claimId,
    required String adjusterUid,
    required String adjusterName,
  }) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx < 0) return const Err(NotFoundFailure());
    final current = _claims[idx];
    if (current.status != ClaimStatus.awaitingReview ||
        (current.assignedAdjusterUid != null &&
            current.assignedAdjusterUid!.isNotEmpty)) {
      return const Err(ConflictFailure());
    }
    final now = _clock.now();
    final updated = current.copyWith(
      status: ClaimStatus.underReview,
      assignedAdjusterUid: adjusterUid,
      assignedAdjusterName: adjusterName,
      statusUpdatedAt: now,
      updatedAt: now,
    );
    _claims[idx] = updated;
    _appendEvent(
      claimId,
      'claim_under_review',
      adjusterUid,
      'awaiting_review',
      'under_review',
    );
    return Ok(updated);
  }

  @override
  Future<Result<ClaimSummary>> requestInfo({
    required String claimId,
    required List<InfoRequestItemInput> items,
    String? message,
  }) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx < 0) return const Err(NotFoundFailure());
    final current = _claims[idx];
    if (current.status != ClaimStatus.underReview) {
      return const Err(ValidationFailure({'status': 'illegal_transition'}));
    }
    final now = _clock.now();
    final updated = current.copyWith(
      status: ClaimStatus.requiresInfo,
      statusUpdatedAt: now,
      updatedAt: now,
      infoRequest: ClaimInfoRequest(
        status: 'open',
        itemCount: items.length,
        requestedAt: now,
        message: message?.trim() ?? '',
      ),
    );
    _claims[idx] = updated;
    _appendEvent(
      claimId,
      'claim_requires_info',
      _defaultAdjusterUid,
      'under_review',
      'requires_info',
    );
    return Ok(updated);
  }

  @override
  Future<Result<ClaimSummary>> rejectClaim({
    required String claimId,
    required String reasonCode,
    required String note,
  }) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx < 0) return const Err(NotFoundFailure());
    final current = _claims[idx];
    if (current.status != ClaimStatus.underReview) {
      return const Err(ValidationFailure({'status': 'illegal_transition'}));
    }
    final now = _clock.now();
    final updated = current.copyWith(
      status: ClaimStatus.rejected,
      statusUpdatedAt: now,
      updatedAt: now,
      decision: ClaimDecision(
        type: 'rejected',
        reasonCode: reasonCode,
        note: note.trim(),
        decidedAt: now,
      ),
    );
    _claims[idx] = updated;
    _appendEvent(
      claimId,
      'claim_rejected',
      _defaultAdjusterUid,
      'under_review',
      'rejected',
    );
    return Ok(updated);
  }

  @override
  Future<Result<ClaimSummary>> approveClaim({
    required String claimId,
    required ApproveVisitInput officeVisit,
  }) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx < 0) return const Err(NotFoundFailure());
    final current = _claims[idx];
    if (current.status != ClaimStatus.underReview) {
      return const Err(ValidationFailure({'status': 'illegal_transition'}));
    }
    final now = _clock.now();
    final updated = current.copyWith(
      status: ClaimStatus.approved,
      statusUpdatedAt: now,
      updatedAt: now,
      decision: ClaimDecision(
        type: 'approved',
        decidedAt: now,
        approvedAmountDzd: officeVisit.approvedAmountDzd,
      ),
      officeVisit: ClaimOfficeVisit(
        branchId: officeVisit.branchId,
        windowStart: officeVisit.windowStart,
        windowEnd: officeVisit.windowEnd,
        documents: List.unmodifiable(officeVisit.documents),
        instructions: officeVisit.instructions ?? '',
        status: 'scheduled',
      ),
    );
    _claims[idx] = updated;
    _appendEvent(
      claimId,
      'claim_approved',
      _defaultAdjusterUid,
      'under_review',
      'approved',
    );
    return Ok(updated);
  }

  @override
  Future<Result<ClaimSummary>> closeClaim({required String claimId}) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx < 0) return const Err(NotFoundFailure());
    final current = _claims[idx];
    if (current.status != ClaimStatus.approved) {
      return const Err(ValidationFailure({'status': 'illegal_transition'}));
    }
    final now = _clock.now();
    final updated = current.copyWith(
      status: ClaimStatus.closed,
      statusUpdatedAt: now,
      updatedAt: now,
    );
    _claims[idx] = updated;
    _appendEvent(
      claimId,
      'claim_closed',
      _defaultAdjusterUid,
      'approved',
      'closed',
    );
    return Ok(updated);
  }

  @override
  Future<Result<String>> verifyPolicy({
    required String claimId,
    required String vehicleId,
    required String result,
    String? note,
  }) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx < 0) return const Err(NotFoundFailure());
    final now = _clock.now();
    _claims[idx] = _claims[idx].copyWith(
      policyVerificationStatus: result,
      updatedAt: now,
    );
    _appendEvent(claimId, 'policy_verified', _defaultAdjusterUid, null, null);
    return Ok(result);
  }

  @override
  Future<Result<PlateCheckResult>> setPlateCheck({
    required String claimId,
    required String result,
  }) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx < 0) return const Err(NotFoundFailure());
    final now = _clock.now();
    final check = PlateCheckResult(
      result: result,
      by: _defaultAdjusterUid,
      at: now,
    );
    _claims[idx] = _claims[idx].copyWith(plateCheck: check, updatedAt: now);
    _appendEvent(claimId, 'plate_check', _defaultAdjusterUid, null, null);
    return Ok(check);
  }

  void _appendEvent(
    String claimId,
    String type,
    String actorUid,
    String? from,
    String? to,
  ) {
    final list = _eventsByClaim.putIfAbsent(claimId, () => []);
    list.add(
      ClaimEvent(
        id: 'evt_${claimId}_${list.length + 1}',
        type: type,
        actorUid: actorUid,
        actorRole: 'adjuster',
        from: from,
        to: to,
        at: _clock.now(),
      ),
    );
  }
}
