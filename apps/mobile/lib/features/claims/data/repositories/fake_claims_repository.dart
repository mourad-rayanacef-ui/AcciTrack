import 'dart:async';

import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/domain/repositories/claims_repository.dart';

final class FakeClaimsRepository implements ClaimsRepository {
  FakeClaimsRepository(this._seedData) {
    for (final key in _seedData.claimRegistry.keys) {
      if (key != 'base') {
        _items.add(_seedData.claimRegistry.spawn(key));
      }
    }
    _items.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
  }

  final SeedData _seedData;
  final List<ClaimSummary> _items = [];
  final StreamController<List<ClaimSummary>> _controller =
      StreamController<List<ClaimSummary>>.broadcast();

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(List.unmodifiable(_items));
    }
  }

  @override
  Future<Result<List<ClaimSummary>>> getClaims({
    String? driverUid,
    ClaimStatus? status,
  }) async {
    Iterable<ClaimSummary> filtered = _items;
    if (driverUid != null) {
      filtered = filtered.where((c) => c.driverUid == driverUid);
    }
    if (status != null) {
      filtered = filtered.where((c) => c.status == status);
    }
    return Ok(List.unmodifiable(filtered));
  }

  @override
  Future<Result<ClaimSummary>> getClaimById(String id) async {
    final match = _items.where((c) => c.id == id).firstOrNull;
    if (match != null) {
      return Ok(match);
    }
    return const Err(NotFoundFailure());
  }

  @override
  Future<Result<List<ClaimSummary>>> getActiveClaims({
    String? driverUid,
  }) async {
    var filtered = _items.where(
      (c) =>
          c.status != ClaimStatus.closed &&
          c.status != ClaimStatus.withdrawn,
    );
    if (driverUid != null) {
      filtered = filtered.where((c) => c.driverUid == driverUid);
    }
    return Ok(List.unmodifiable(filtered));
  }

  @override
  Future<Result<ClaimSummary>> saveClaim(ClaimSummary claim) async {
    final index = _items.indexWhere((c) => c.id == claim.id);
    if (index >= 0) {
      _items[index] = claim;
    } else {
      _items.add(claim);
    }
    _items.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    _emit();
    return Ok(claim);
  }

  @override
  Stream<List<ClaimSummary>> watchDriverClaims({
    required String driverUid,
    int limit = 25,
  }) async* {
    List<ClaimSummary> filterFor(List<ClaimSummary> source) {
      return source
          .where((c) => driverUid.isEmpty || c.driverUid == driverUid)
          .take(limit)
          .toList(growable: false);
    }

    yield filterFor(_items);
    yield* _controller.stream.map(filterFor);
  }

  @override
  Future<Result<ClaimsPage>> fetchDriverClaimsPage({
    required String driverUid,
    Object? cursor,
    int limit = 25,
  }) async {
    final filtered = _items
        .where((c) => driverUid.isEmpty || c.driverUid == driverUid)
        .toList(growable: false);
    final start = cursor is int ? cursor : 0;
    if (start >= filtered.length) {
      return const Ok(ClaimsPage(items: [], hasMore: false));
    }
    final end = (start + limit).clamp(0, filtered.length);
    final page = filtered.sublist(start, end);
    return Ok(
      ClaimsPage(
        items: page,
        hasMore: end < filtered.length,
        nextCursor: end < filtered.length ? end : null,
      ),
    );
  }

  @override
  Future<Result<ClaimDetailBundle>> loadClaimDetailParallel(
    String claimId,
  ) async {
    final claimRes = await getClaimById(claimId);
    if (claimRes is Err<ClaimSummary>) {
      return Err(claimRes.failure);
    }
    final claim = (claimRes as Ok<ClaimSummary>).value;
    final events = _buildFakeEvents(claim);
    final evidence = _buildFakeEvidence(claim);
    final answers = ClaimAnswersBundle(
      answers: <String, Object?>{
        'vehicle': claim.vehicleLabel,
        'party_side': 'A',
        'accident_at':
            (claim.accidentAt ?? claim.submittedAt).toIso8601String(),
        'accident_location': const <String, Object?>{
          'lat': 36.7538,
          'lng': 3.0588,
          'address': 'Rue Didouche Mourad, Algiers Centre',
        },
        'driver_is_insured': true,
        'insured_name': claim.driverName,
        'no_other_vehicle': false,
        'other_make_type': 'Peugeot 208',
        'other_plate': '09876-115-16',
        'injuries': claim.hasInjuries ?? false,
      },
      notes: 'Front bumper collision at low speed near roundabout.',
    );

    return Ok(
      ClaimDetailBundle(
        claim: claim,
        events: events,
        evidence: evidence,
        answers: answers,
      ),
    );
  }

  @override
  Future<Result<void>> withdrawClaim({
    required String claimId,
    String? reason,
  }) async {
    final index = _items.indexWhere((c) => c.id == claimId);
    if (index < 0) return const Err(NotFoundFailure());
    final existing = _items[index];
    final allowed = existing.status == ClaimStatus.submitted ||
        existing.status == ClaimStatus.awaitingReview ||
        existing.status == ClaimStatus.underReview ||
        existing.status == ClaimStatus.requiresInfo;
    if (!allowed) {
      return const Err(IllegalTransitionFailure());
    }
    _items[index] = existing.copyWith(
      status: ClaimStatus.withdrawn,
      statusUpdatedAt: existing.statusUpdatedAt.add(const Duration(seconds: 1)),
    );
    _emit();
    return const Ok(null);
  }

  List<ClaimEvent> _buildFakeEvents(ClaimSummary claim) {
    final base = claim.submittedAt;
    final events = <ClaimEvent>[
      ClaimEvent(
        id: '${claim.id}_evt_1',
        type: 'claim_submitted',
        actorUid: claim.driverUid,
        actorRole: 'driver',
        to: 'submitted',
        at: base,
      ),
      ClaimEvent(
        id: '${claim.id}_evt_2',
        type: 'claim_awaiting_review',
        actorUid: 'system',
        actorRole: 'system',
        from: 'submitted',
        to: 'awaiting_review',
        at: base.add(const Duration(minutes: 2)),
      ),
    ];

    if (claim.status == ClaimStatus.underReview ||
        claim.status == ClaimStatus.requiresInfo ||
        claim.status == ClaimStatus.approved ||
        claim.status == ClaimStatus.rejected ||
        claim.status == ClaimStatus.closed) {
      events.add(
        ClaimEvent(
          id: '${claim.id}_evt_3',
          type: 'claim_under_review',
          actorUid: 'adj_01',
          actorRole: 'adjuster',
          from: 'awaiting_review',
          to: 'under_review',
          at: base.add(const Duration(minutes: 10)),
        ),
      );
    }

    if (claim.status == ClaimStatus.requiresInfo) {
      events.add(
        ClaimEvent(
          id: '${claim.id}_evt_4',
          type: 'claim_requires_info',
          actorUid: 'adj_01',
          actorRole: 'adjuster',
          from: 'under_review',
          to: 'requires_info',
          at: claim.statusUpdatedAt,
        ),
      );
    } else if (claim.status == ClaimStatus.approved) {
      events.add(
        ClaimEvent(
          id: '${claim.id}_evt_4',
          type: 'claim_approved',
          actorUid: 'adj_01',
          actorRole: 'adjuster',
          from: 'under_review',
          to: 'approved',
          at: claim.statusUpdatedAt,
        ),
      );
    } else if (claim.status == ClaimStatus.rejected) {
      events.add(
        ClaimEvent(
          id: '${claim.id}_evt_4',
          type: 'claim_rejected',
          actorUid: 'adj_01',
          actorRole: 'adjuster',
          from: 'under_review',
          to: 'rejected',
          at: claim.statusUpdatedAt,
        ),
      );
    } else if (claim.status == ClaimStatus.withdrawn) {
      events.add(
        ClaimEvent(
          id: '${claim.id}_evt_4',
          type: 'claim_withdrawn',
          actorUid: claim.driverUid,
          actorRole: 'driver',
          to: 'withdrawn',
          at: claim.statusUpdatedAt,
        ),
      );
    } else if (claim.status == ClaimStatus.closed) {
      events.add(
        ClaimEvent(
          id: '${claim.id}_evt_5',
          type: 'claim_closed',
          actorUid: 'adj_01',
          actorRole: 'adjuster',
          from: 'approved',
          to: 'closed',
          at: claim.statusUpdatedAt,
        ),
      );
    }

    return events;
  }

  List<ClaimEvidenceItem> _buildFakeEvidence(ClaimSummary claim) {
    final seedItems = _seedData.evidenceRegistry.keys
        .take(claim.evidenceCount.clamp(0, 4))
        .map(_seedData.evidenceRegistry.spawn)
        .toList();
    return [
      for (var i = 0; i < seedItems.length; i++)
        ClaimEvidenceItem(
          id: seedItems[i].id,
          slotKey: i == 0 ? 'plate_closeup' : 'scene_photos',
          kind: seedItems[i].type.value == 'document' ? 'document' : 'photo',
          type: seedItems[i].type.value,
          storagePath: 'claims/${claim.id}/evidence/${seedItems[i].id}.webp',
          thumbPath: 'claims/${claim.id}/evidence/${seedItems[i].id}_thumb.webp',
          sha256: seedItems[i].sha256Webp,
          originalSha256: seedItems[i].sha256Original,
          width: seedItems[i].width,
          height: seedItems[i].height,
          sizeBytes: seedItems[i].sizeBytes,
          capturedAt: seedItems[i].capturedAt,
          uploadedAt: claim.submittedAt,
          addedLater: i >= seedItems.length - claim.addedLaterCount &&
              claim.addedLaterCount > 0,
          integrityStatus: 'ok',
        ),
    ];
  }
}
