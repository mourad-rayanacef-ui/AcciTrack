import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/application/submission_progress_provider.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/presentation/widgets/claim_list_card.dart';
import 'package:mobile/features/home/application/home_providers.dart';

class Dr05ClaimsScreen extends ConsumerStatefulWidget {
  const Dr05ClaimsScreen({super.key});

  @override
  ConsumerState<Dr05ClaimsScreen> createState() => _Dr05ClaimsScreenState();
}

class _Dr05ClaimsScreenState extends ConsumerState<Dr05ClaimsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.maxScrollExtent <= 0) return false;
    if (notification.metrics.pixels >=
        notification.metrics.maxScrollExtent * 0.8) {
      unawaited(ref.read(myClaimsProvider.notifier).loadMore());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isOffline =
        ref.watch(isOfflineProvider) || !ref.watch(isOnlineProvider);
    final claimsAsync = ref.watch(myClaimsProvider);
    final draftSummaries = ref.watch(
          localDraftSummariesProvider.select((v) => v.valueOrNull),
        ) ??
        const <DraftCardSummary>[];
    final queuedItems = ref.watch(
          queuedSubmissionsProvider.select((v) => v.valueOrNull),
        ) ??
        const <SubmissionProgress>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.dr05Title ?? 'My claims'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n?.dr05TabInProgress ?? 'In progress'),
            Tab(text: l10n?.dr05TabClosed ?? 'Closed'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/claims/new'),
        icon: const Icon(Icons.add),
        label: Text(l10n?.dr05NewClaimButton ?? 'New claim'),
      ),
      body: Column(
        children: [
          if (isOffline) const OfflineBanner(),
          Expanded(
            child: claimsAsync.when(
              loading: _buildSkeletonList,
              error: (err, _) => ErrorView(
                message: l10n?.dr05LoadError ?? 'Failed to load claims',
                onRetry: () => ref.read(myClaimsProvider.notifier).refresh(),
              ),
              data: (state) {
                final inProgress = state.claims.where((c) {
                  return c.status == ClaimStatus.submitted ||
                      c.status == ClaimStatus.awaitingReview ||
                      c.status == ClaimStatus.underReview ||
                      c.status == ClaimStatus.requiresInfo;
                }).toList(growable: false);

                final closed = state.claims.where((c) {
                  return c.status == ClaimStatus.approved ||
                      c.status == ClaimStatus.rejected ||
                      c.status == ClaimStatus.closed ||
                      c.status == ClaimStatus.withdrawn;
                }).toList(growable: false);

                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildInProgressList(
                      queuedItems: queuedItems,
                      draftSummaries: draftSummaries,
                      claims: inProgress,
                      isLoadingMore: state.isLoadingMore,
                    ),
                    _buildClosedList(
                      closed,
                      isLoadingMore: state.isLoadingMore,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInProgressList({
    required List<SubmissionProgress> queuedItems,
    required List<DraftCardSummary> draftSummaries,
    required List<ClaimSummary> claims,
    required bool isLoadingMore,
  }) {
    final l10n = AppLocalizations.of(context);
    if (queuedItems.isEmpty && draftSummaries.isEmpty && claims.isEmpty) {
      return Center(
        child: EmptyState(
          title: l10n?.dr05EmptyTitle ?? 'No claims in this tab',
          subtitle: l10n?.dr05EmptySubtitle ??
              'When you report an accident, your claims will appear here.',
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: RefreshIndicator(
        onRefresh: () => ref.read(myClaimsProvider.notifier).refresh(),
        child: CustomScrollView(
          key: const ValueKey('dr05_in_progress_scroll'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverPadding(padding: EdgeInsets.only(top: AppSpacing.md)),
            if (queuedItems.isNotEmpty) ...[
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                sliver: SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(
                      l10n?.dr05QueuedHeader ?? 'Queued & sending',
                      style: AppTypography.label
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                sliver: SliverList.builder(
                  itemCount: queuedItems.length,
                  addAutomaticKeepAlives: false,
                  itemBuilder: (_, index) =>
                      Dr05QueuedCard(item: queuedItems[index]),
                ),
              ),
            ],
            if (draftSummaries.isNotEmpty) ...[
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                sliver: SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(
                      l10n?.dr05DraftsHeader ?? 'Saved drafts',
                      style: AppTypography.label
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                sliver: SliverList.builder(
                  itemCount: draftSummaries.length,
                  addAutomaticKeepAlives: false,
                  itemBuilder: (_, index) =>
                      Dr05DraftCard(summary: draftSummaries[index]),
                ),
              ),
            ],
            if (claims.isNotEmpty) ...[
              if (draftSummaries.isNotEmpty || queuedItems.isNotEmpty)
                SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  sliver: SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.xs,
                        bottom: AppSpacing.sm,
                      ),
                      child: Text(
                        l10n?.dr05SubmittedHeader ?? 'Submitted claims',
                        style: AppTypography.label
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ),
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                sliver: SliverFixedExtentList.builder(
                  itemExtent: Dr05ClaimCard.cardExtent,
                  itemCount: claims.length,
                  addAutomaticKeepAlives: false,
                  itemBuilder: (_, index) => Dr05ClaimCard(
                    key: ValueKey('row_${claims[index].id}'),
                    claim: claims[index],
                  ),
                ),
              ),
            ],
            if (isLoadingMore)
              const SliverPadding(
                padding: EdgeInsets.all(AppSpacing.md),
                sliver: SliverToBoxAdapter(
                  child: SkeletonBox(width: double.infinity, height: 96),
                ),
              ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 84)),
          ],
        ),
      ),
    );
  }

  Widget _buildClosedList(
    List<ClaimSummary> items, {
    required bool isLoadingMore,
  }) {
    final l10n = AppLocalizations.of(context);
    if (items.isEmpty) {
      return Center(
        child: EmptyState(
          title: l10n?.dr05EmptyTitle ?? 'No claims in this tab',
          subtitle: l10n?.dr05EmptySubtitle ??
              'When you report an accident, your claims will appear here.',
        ),
      );
    }

    final totalCount = items.length + (isLoadingMore ? 1 : 0);
    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: RefreshIndicator(
        onRefresh: () => ref.read(myClaimsProvider.notifier).refresh(),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            84,
          ),
          itemCount: totalCount,
          itemExtent: Dr05ClaimCard.cardExtent,
          addAutomaticKeepAlives: false,
          itemBuilder: (context, index) {
            if (index >= items.length) {
              return const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: SkeletonBox(width: double.infinity, height: 112),
              );
            }
            final claim = items[index];
            return Dr05ClaimCard(
              key: ValueKey('closed_${claim.id}'),
              claim: claim,
            );
          },
        ),
      ),
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 4,
      itemExtent: Dr05ClaimCard.cardExtent,
      itemBuilder: (_, __) => const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm),
        child: SkeletonBox(width: double.infinity, height: 112),
      ),
    );
  }
}
