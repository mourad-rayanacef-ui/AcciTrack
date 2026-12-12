import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/rate_limit/debouncer.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/reference/domain/entities/branch.dart';
import 'package:mobile/features/staff/application/staff_providers.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';
import 'package:mobile/features/staff/presentation/widgets/pp19_take_case_dialog.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_claim_card.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_queue_filters_bar.dart';

class Ad01QueueScreen extends ConsumerStatefulWidget {
  const Ad01QueueScreen({super.key});

  @override
  ConsumerState<Ad01QueueScreen> createState() => _Ad01QueueScreenState();
}

class _Ad01QueueScreenState extends ConsumerState<Ad01QueueScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Debouncer _searchDebouncer = Debouncer(
    const Duration(milliseconds: 250),
  );

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebouncer.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 240) {
      ref.read(staffQueueControllerProvider.notifier).loadMore();
    }
  }

  void _onSearchChanged(String query) {
    _searchDebouncer.run(() {
      if (!mounted) return;
      final cur = ref.read(staffQueueFilterProvider);
      ref.read(staffQueueFilterProvider.notifier).state = cur.copyWith(
        searchQuery: query.trim(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isOffline = !ref.watch(isOnlineProvider);
    final activeTab = ref.watch(staffQueueTabProvider);
    final filter = ref.watch(staffQueueFilterProvider);
    final counts =
        ref.watch(staffQueueCountsProvider).valueOrNull ??
        const StaffQueueCounts();
    final queueAsync = ref.watch(staffQueueControllerProvider);
    final insurerId = ref.watch(staffInsurerIdProvider);
    final branchId = ref.watch(staffBranchIdProvider);
    final insurers = ref.watch(insurersProvider).valueOrNull ?? const [];
    final branches =
        ref.watch(branchesByInsurerProvider(insurerId)).valueOrNull ??
        const <Branch>[];
    final isReadOnly = ref.watch(staffIsReadOnlyProvider);
    final now = ref.read(clockProvider).now();

    final insurerName = insurers
            .where((i) => i.id == insurerId)
            .map((i) => i.name)
            .firstOrNull ??
        'Assurances Atlas';
    final branchName = branchId == null
        ? null
        : branches
            .where((b) => b.id == branchId)
            .map((b) => b.name)
            .firstOrNull;
    final headerSub =
        branchName != null ? '$insurerName · $branchName' : insurerName;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (isOffline) const OfflineBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              headerSub,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              l10n?.ad01Title ?? 'Claims queue',
                              style: AppTypography.h1,
                            ),
                          ],
                        ),
                      ),
                      IconButton.outlined(
                        onPressed: () => context.push('/notifications'),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          side: const BorderSide(color: AppColors.border),
                          backgroundColor: AppColors.surface,
                        ),
                        icon: const Icon(Icons.notifications_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  StaffQueueFiltersBar(
                    searchController: _searchController,
                    activeTab: activeTab,
                    counts: counts,
                    filter: filter,
                    branches: branches,
                    onSearchChanged: _onSearchChanged,
                    onTabChanged: (tab) =>
                        ref.read(staffQueueTabProvider.notifier).state = tab,
                    onPickStatus: () => _pickStatusFilter(context, filter),
                    onPickDateRange: () => _pickDateRange(context, filter),
                    onPickBranch: () =>
                        _pickBranchFilter(context, filter, branches),
                    onClearFilters: () {
                      _searchController.clear();
                      ref.read(staffQueueFilterProvider.notifier).state =
                          const StaffQueueFilter();
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: queueAsync.when(
                loading: () => const _Ad01SkeletonList(),
                error: (err, _) => ErrorView(
                  error: err,
                  onRetry: () =>
                      ref.read(staffQueueControllerProvider.notifier).refresh(),
                ),
                data: (state) {
                  if (state.items.isEmpty) {
                    return EmptyState(
                      title: l10n?.ad01EmptyTitle ?? 'No claims in this queue',
                      subtitle: l10n?.ad01EmptySubtitle,
                    );
                  }
                  final showTakeAction =
                      activeTab == StaffQueueTab.newest && !isReadOnly;
                  final itemExtent = showTakeAction ? 204.0 : 144.0;
                  final totalRows =
                      state.items.length + (state.isLoadingMore ? 1 : 0);

                  return RefreshIndicator(
                    onRefresh: () => ref
                        .read(staffQueueControllerProvider.notifier)
                        .refresh(),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      itemExtent: itemExtent,
                      itemCount: totalRows,
                      itemBuilder: (context, index) {
                        if (index >= state.items.length) {
                          return const Center(child: SkeletonListTile());
                        }
                        final claim = state.items[index];
                        return StaffClaimCard(
                          key: ValueKey('ad01_claim_${claim.id}'),
                          claim: claim,
                          now: now,
                          onTap: () => context.push('/staff/claims/${claim.id}'),
                          onTakeCase: (showTakeAction &&
                                  claim.status == ClaimStatus.awaitingReview)
                              ? () => Pp19TakeCaseDialog.show(context, claim)
                              : null,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickStatusFilter(
    BuildContext context,
    StaffQueueFilter current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final options = <(ClaimStatus?, String)>[
      (null, l10n?.ad01FilterAll ?? 'All'),
      (ClaimStatus.awaitingReview, l10n?.ad01StatusNew ?? 'New'),
      (ClaimStatus.underReview, l10n?.ad01StatusInReview ?? 'In review'),
      (
        ClaimStatus.requiresInfo,
        l10n?.ad01StatusInfoRequested ?? 'Information requested',
      ),
      (ClaimStatus.approved, l10n?.ad01StatusApproved ?? 'Approved'),
      (ClaimStatus.rejected, l10n?.ad01StatusRejected ?? 'Rejected'),
      (ClaimStatus.closed, l10n?.ad01StatusClosed ?? 'Closed'),
    ];
    final picked = await showModalBottomSheet<ClaimStatus?>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (st, label) in options)
              ListTile(
                title: Text(label),
                trailing: current.status == st
                    ? const Icon(Icons.check, color: AppColors.blue)
                    : null,
                onTap: () => Navigator.of(ctx).pop(st),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    ref.read(staffQueueFilterProvider.notifier).state = picked == null
        ? current.copyWith(clearStatus: true)
        : current.copyWith(status: picked);
  }

  Future<void> _pickDateRange(
    BuildContext context,
    StaffQueueFilter current,
  ) async {
    final now = ref.read(clockProvider).now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 1)),
    );
    if (!mounted || picked == null) return;
    ref.read(staffQueueFilterProvider.notifier).state = current.copyWith(
      fromDate: picked.start,
      toDate: DateTime(
        picked.end.year,
        picked.end.month,
        picked.end.day,
        23,
        59,
        59,
      ),
    );
  }

  Future<void> _pickBranchFilter(
    BuildContext context,
    StaffQueueFilter current,
    List<Branch> branches,
  ) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<String?>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n?.ad01FilterAll ?? 'All'),
              trailing: current.branchId == null
                  ? const Icon(Icons.check, color: AppColors.blue)
                  : null,
              onTap: () => Navigator.of(ctx).pop(''),
            ),
            for (final b in branches)
              ListTile(
                title: Text(b.name),
                trailing: current.branchId == b.id
                    ? const Icon(Icons.check, color: AppColors.blue)
                    : null,
                onTap: () => Navigator.of(ctx).pop(b.id),
              ),
          ],
        ),
      ),
    );
    if (!mounted || picked == null) return;
    ref.read(staffQueueFilterProvider.notifier).state = picked.isEmpty
        ? current.copyWith(clearBranchId: true)
        : current.copyWith(branchId: picked);
  }
}

class _Ad01SkeletonList extends StatelessWidget {
  const _Ad01SkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemExtent: 140,
      itemCount: 4,
      itemBuilder: (_, __) => const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm),
        child: SkeletonBox(width: double.infinity, height: 128),
      ),
    );
  }
}
