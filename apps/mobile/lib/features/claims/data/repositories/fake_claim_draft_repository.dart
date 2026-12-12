import 'dart:async';

import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/repositories/claim_draft_repository.dart';

final class FakeClaimDraftRepository implements ClaimDraftRepository {
  FakeClaimDraftRepository({
    Clock clock = const SystemClock(),
    List<ClaimDraft> initialDrafts = const [],
  }) : _clock = clock {
    for (final d in initialDrafts) {
      _store[d.id] = d.clone();
    }
  }

  final Clock _clock;
  final Map<String, ClaimDraft> _store = {};
  final StreamController<List<ClaimDraft>> _controller =
      StreamController<List<ClaimDraft>>.broadcast();

  @override
  Stream<List<ClaimDraft>> watchDrafts({required String ownerUid}) async* {
    yield _sortedForOwner(ownerUid);
    await for (final _ in _controller.stream) {
      yield _sortedForOwner(ownerUid);
    }
  }

  @override
  Stream<List<ClaimDraft>> watchQueuedDrafts({
    required String ownerUid,
  }) async* {
    yield _sortedForOwner(ownerUid, status: 'queued');
    await for (final _ in _controller.stream) {
      yield _sortedForOwner(ownerUid, status: 'queued');
    }
  }

  @override
  Future<Result<List<ClaimDraft>>> getDrafts({required String ownerUid}) async {
    return Ok(_sortedForOwner(ownerUid));
  }

  @override
  Future<Result<ClaimDraft?>> getDraftById(String draftId) async {
    return Ok(_store[draftId]?.clone());
  }

  @override
  Future<Result<ClaimDraft>> saveDraft(ClaimDraft draft) async {
    final saved = draft.copyWith(updatedAt: _clock.now()).clone();
    _store[saved.id] = saved;
    _emit();
    return Ok(saved.clone());
  }

  @override
  Future<Result<void>> deleteDraft(String draftId) async {
    _store.remove(draftId);
    _emit();
    return const Ok(null);
  }

  List<ClaimDraft> _sortedForOwner(
    String ownerUid, {
    String status = 'draft',
  }) {
    final list = _store.values
        .where((d) => d.driverUid == ownerUid && d.status == status)
        .map((d) => d.clone())
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List<ClaimDraft>.unmodifiable(list);
  }

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(const []);
    }
  }

  void dispose() {
    _controller.close();
  }
}
