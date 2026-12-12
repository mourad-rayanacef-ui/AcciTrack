import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/domain/repositories/evidence_url_repository.dart';
import 'package:mobile/features/staff/data/repositories/fake_staff_claims_repository.dart';
import 'package:mobile/features/staff/data/repositories/firebase_staff_claims_repository.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';
import 'package:mobile/features/staff/domain/repositories/staff_claims_repository.dart';
import 'package:mobile/shared/domain/user_role.dart';

final staffClaimsRepositoryProvider = Provider<StaffClaimsRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  final clock = ref.watch(clockProvider);
  if (env.useFakes) {
    return FakeStaffClaimsRepository(clock: clock);
  }
  return FirebaseStaffClaimsRepository(
    firestore: FirebaseFirestore.instance,
    clock: clock,
  );
});

final staffInsurerIdProvider = Provider<String>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) return 'ins_atlas';
  final insurerId = ref.watch(sessionProvider.select((s) => s.insurerId));
  return insurerId ?? '';
});

final staffBranchIdProvider = Provider<String?>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) return null;
  return ref.watch(sessionProvider.select((s) => s.branchId));
});

final staffIsReadOnlyProvider = Provider<bool>((ref) {
  final role = ref.watch(currentRoleProvider);
  return role != UserRole.adjuster;
});

final staffQueueTabProvider = StateProvider<StaffQueueTab>(
  (ref) => StaffQueueTab.newest,
);

final staffQueueFilterProvider = StateProvider<StaffQueueFilter>(
  (ref) => const StaffQueueFilter(),
);

final staffQueueCountsProvider =
    FutureProvider.autoDispose<StaffQueueCounts>((ref) async {
  final repo = ref.watch(staffClaimsRepositoryProvider);
  final insurerId = ref.watch(staffInsurerIdProvider);
  final branchId = ref.watch(staffBranchIdProvider);
  final session = ref.watch(sessionProvider);
  final uid = session.isAuthenticated ? session.uid : 'usr_adj_01';

  final res = await repo.fetchQueueCounts(
    insurerId: insurerId,
    adjusterUid: uid,
    branchId: branchId,
  );
  return switch (res) {
    Ok(:final value) => value,
    Err() => const StaffQueueCounts(),
  };
});

final class StaffQueueState {
  const StaffQueueState({
    this.items = const <ClaimSummary>[],
    this.hasMore = false,
    this.nextCursor,
    this.isLoadingMore = false,
    this.isFromCache = false,
    this.loadMoreFailure,
  });

  final List<ClaimSummary> items;
  final bool hasMore;
  final Object? nextCursor;
  final bool isLoadingMore;
  final bool isFromCache;
  final Failure? loadMoreFailure;

  StaffQueueState copyWith({
    List<ClaimSummary>? items,
    bool? hasMore,
    Object? nextCursor,
    bool clearCursor = false,
    bool? isLoadingMore,
    bool? isFromCache,
    Failure? loadMoreFailure,
    bool clearLoadMoreFailure = false,
  }) {
    return StaffQueueState(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache: isFromCache ?? this.isFromCache,
      loadMoreFailure: clearLoadMoreFailure
          ? null
          : (loadMoreFailure ?? this.loadMoreFailure),
    );
  }
}

final staffQueueControllerProvider =
    AsyncNotifierProvider.autoDispose<StaffQueueController, StaffQueueState>(
  StaffQueueController.new,
);

final class StaffQueueController
    extends AutoDisposeAsyncNotifier<StaffQueueState> {
  @override
  Future<StaffQueueState> build() async {
    final tab = ref.watch(staffQueueTabProvider);
    final filter = ref.watch(staffQueueFilterProvider);
    return _fetchPage(tab: tab, filter: filter);
  }

  Future<StaffQueueState> _fetchPage({
    required StaffQueueTab tab,
    required StaffQueueFilter filter,
    Object? cursor,
  }) async {
    final repo = ref.read(staffClaimsRepositoryProvider);
    final insurerId = ref.read(staffInsurerIdProvider);
    final branchId = ref.read(staffBranchIdProvider);
    final session = ref.read(sessionProvider);
    final adjusterUid = session.isAuthenticated ? session.uid : 'usr_adj_01';

    final res = await repo.fetchQueuePage(
      insurerId: insurerId,
      tab: tab,
      adjusterUid: adjusterUid,
      branchId: branchId,
      filter: filter,
      cursor: cursor,
    );
    return switch (res) {
      Ok(:final value) => StaffQueueState(
          items: value.items,
          hasMore: value.hasMore,
          nextCursor: value.nextCursor,
          isFromCache: value.isFromCache,
        ),
      Err(:final failure) => throw Exception(failure.code),
    };
  }

  Future<void> refresh() async {
    ref.invalidate(staffQueueCountsProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final tab = ref.read(staffQueueTabProvider);
      final filter = ref.read(staffQueueFilterProvider);
      return _fetchPage(tab: tab, filter: filter);
    });
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreFailure: true),
    );
    final tab = ref.read(staffQueueTabProvider);
    final filter = ref.read(staffQueueFilterProvider);
    final repo = ref.read(staffClaimsRepositoryProvider);
    final insurerId = ref.read(staffInsurerIdProvider);
    final branchId = ref.read(staffBranchIdProvider);
    final session = ref.read(sessionProvider);
    final adjusterUid = session.isAuthenticated ? session.uid : 'usr_adj_01';

    final res = await repo.fetchQueuePage(
      insurerId: insurerId,
      tab: tab,
      adjusterUid: adjusterUid,
      branchId: branchId,
      filter: filter,
      cursor: current.nextCursor,
    );
    switch (res) {
      case Ok(:final value):
        state = AsyncData(
          current.copyWith(
            items: [...current.items, ...value.items],
            hasMore: value.hasMore,
            nextCursor: value.nextCursor,
            clearCursor: value.nextCursor == null,
            isLoadingMore: false,
            isFromCache: value.isFromCache,
          ),
        );
      case Err(:final failure):
        state = AsyncData(
          current.copyWith(
            isLoadingMore: false,
            loadMoreFailure: failure,
          ),
        );
    }
  }
}

final staffCaseReviewProvider = FutureProvider.autoDispose
    .family<ClaimDetailBundle, String>((ref, claimId) async {
  final repo = ref.watch(staffClaimsRepositoryProvider);
  final res = await repo.loadCaseReviewParallel(claimId);
  return switch (res) {
    Ok(:final value) => value,
    Err(:final failure) => throw Exception(failure.code),
  };
});

final staffEvidenceUrlsProvider = FutureProvider.autoDispose.family<
    Map<String, EvidenceSignedUrlEntry>,
    ({String claimId, String idsKey})>((ref, args) async {
  final ids = args.idsKey
      .split(',')
      .where((e) => e.trim().isNotEmpty)
      .toList(growable: false);
  if (ids.isEmpty) return const <String, EvidenceSignedUrlEntry>{};

  final repo = ref.watch(evidenceUrlRepositoryProvider);
  final res = await repo.getEvidenceUrls(
    claimId: args.claimId,
    evidenceIds: ids,
  );
  return switch (res) {
    Ok(:final value) => value,
    Err(:final failure) => throw Exception(failure.code),
  };
});

final staffActionBusyProvider =
    StateProvider.autoDispose<bool>((ref) => false);

final staffDecisionControllerProvider =
    Provider<StaffDecisionController>((ref) {
  return StaffDecisionController(ref);
});

final class StaffDecisionController {
  StaffDecisionController(this._ref);
  final Ref _ref;

  Future<Result<ClaimSummary>> assignClaim(String claimId) async {
    final repo = _ref.read(staffClaimsRepositoryProvider);
    final session = _ref.read(sessionProvider);
    final adjusterUid = session.isAuthenticated ? session.uid : 'usr_adj_01';
    final adjusterName = session.displayName.trim().isNotEmpty
        ? session.displayName
        : 'Adjuster';
    final res = await repo.assignClaim(
      claimId: claimId,
      adjusterUid: adjusterUid,
      adjusterName: adjusterName,
    );
    if (res is Ok<ClaimSummary>) _refreshClaim(claimId);
    return res;
  }

  Future<Result<ClaimSummary>> requestInfo({
    required String claimId,
    required List<InfoRequestItemInput> items,
    String? message,
  }) async {
    final repo = _ref.read(staffClaimsRepositoryProvider);
    final res = await repo.requestInfo(
      claimId: claimId,
      items: items,
      message: message,
    );
    if (res is Ok<ClaimSummary>) _refreshClaim(claimId);
    return res;
  }

  Future<Result<ClaimSummary>> rejectClaim({
    required String claimId,
    required String reasonCode,
    required String note,
  }) async {
    final repo = _ref.read(staffClaimsRepositoryProvider);
    final res = await repo.rejectClaim(
      claimId: claimId,
      reasonCode: reasonCode,
      note: note,
    );
    if (res is Ok<ClaimSummary>) _refreshClaim(claimId);
    return res;
  }

  Future<Result<ClaimSummary>> approveClaim({
    required String claimId,
    required ApproveVisitInput officeVisit,
  }) async {
    final repo = _ref.read(staffClaimsRepositoryProvider);
    final res = await repo.approveClaim(
      claimId: claimId,
      officeVisit: officeVisit,
    );
    if (res is Ok<ClaimSummary>) _refreshClaim(claimId);
    return res;
  }

  Future<Result<ClaimSummary>> closeClaim(String claimId) async {
    final repo = _ref.read(staffClaimsRepositoryProvider);
    final res = await repo.closeClaim(claimId: claimId);
    if (res is Ok<ClaimSummary>) _refreshClaim(claimId);
    return res;
  }

  Future<Result<String>> verifyPolicy({
    required String claimId,
    required String vehicleId,
    required String result,
    String? note,
  }) async {
    final repo = _ref.read(staffClaimsRepositoryProvider);
    final res = await repo.verifyPolicy(
      claimId: claimId,
      vehicleId: vehicleId,
      result: result,
      note: note,
    );
    if (res is Ok<String>) _refreshClaim(claimId);
    return res;
  }

  Future<Result<PlateCheckResult>> setPlateCheck({
    required String claimId,
    required String result,
  }) async {
    final repo = _ref.read(staffClaimsRepositoryProvider);
    final res = await repo.setPlateCheck(claimId: claimId, result: result);
    if (res is Ok<PlateCheckResult>) _refreshClaim(claimId);
    return res;
  }

  void _refreshClaim(String claimId) {
    _ref.invalidate(staffCaseReviewProvider(claimId));
    _ref.invalidate(staffQueueCountsProvider);
    _ref.invalidate(staffQueueControllerProvider);
  }
}
