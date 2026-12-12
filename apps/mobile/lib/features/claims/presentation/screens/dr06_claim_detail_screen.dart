import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/presentation/widgets/claim_detail_sections.dart';
import 'package:mobile/features/claims/presentation/widgets/evidence_photo_view.dart';
import 'package:mobile/features/claims/presentation/widgets/pp14_withdraw_claim_sheet.dart';
import 'package:mobile/features/claims/presentation/widgets/schema_answer_view.dart';
import 'package:mobile/features/home/application/home_providers.dart';

class Dr06ClaimDetailScreen extends ConsumerWidget {
  const Dr06ClaimDetailScreen({required this.claimId, super.key});

  final String claimId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isOffline =
        ref.watch(isOfflineProvider) || !ref.watch(isOnlineProvider);
    final bundleAsync = ref.watch(claimDetailBundleProvider(claimId));
    final optimisticItems = ref.watch(
      optimisticAddedEvidenceProvider.select(
        (m) => m[claimId] ?? const <ClaimEvidenceItem>[],
      ),
    );
    final attachError = ref.watch(attachRejectionFailureProvider(claimId));
    final schema = ref.watch(
      claimDetailSchemaProvider.select((s) => s.valueOrNull),
    );
    final now = ref.read(clockProvider).now();

    return bundleAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(
          title: Text(l10n?.dr06DetailsTitle ?? 'Claim Details'),
        ),
        body: Column(
          children: [
            if (isOffline) const OfflineBanner(),
            const Expanded(child: _Dr06Skeleton()),
          ],
        ),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(
          title: Text(l10n?.dr06DetailsTitle ?? 'Claim Details'),
        ),
        body: Column(
          children: [
            if (isOffline) const OfflineBanner(),
            Expanded(
              child: ErrorView(
                message: l10n?.dr06LoadError ?? 'Failed to load claim details',
                onRetry: () =>
                    ref.invalidate(claimDetailBundleProvider(claimId)),
              ),
            ),
          ],
        ),
      ),
      data: (bundle) {
        if (bundle == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(l10n?.dr06DetailsTitle ?? 'Claim Details'),
            ),
            body: EmptyState(
              title: l10n?.dr06NotFound ?? 'Claim not found',
              subtitle: l10n?.dr05EmptySubtitle ?? '',
            ),
          );
        }

        final claim = bundle.claim;
        final canWithdraw = claim.status == ClaimStatus.submitted ||
            claim.status == ClaimStatus.awaitingReview ||
            claim.status == ClaimStatus.underReview ||
            claim.status == ClaimStatus.requiresInfo;
        final canAddEvidence = canWithdraw;
        final mergedEvidence = _mergeEvidence(
          bundle.evidence,
          optimisticItems,
        );

        return Scaffold(
          appBar: AppBar(
            title: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(claim.claimNumber),
            ),
            actions: [
              if (canWithdraw)
                PopupMenuButton<String>(
                  onSelected: (val) async {
                    if (val == 'withdraw') {
                      await _handleWithdraw(context, ref, claim);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'withdraw',
                      child: Text(
                        l10n?.dr06WithdrawOption ?? 'Withdraw claim',
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          body: Column(
            children: [
              if (isOffline) const OfflineBanner(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(claimDetailBundleProvider(claimId));
                    await ref.read(claimDetailBundleProvider(claimId).future);
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (attachError != null) ...[
                          _AttachRollbackBanner(
                            failure: attachError,
                            onDismiss: () => ref
                                .read(
                                  attachRejectionFailureProvider(claimId)
                                      .notifier,
                                )
                                .state = null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        Dr06StatusCard(claim: claim, now: now),
                        const SizedBox(height: AppSpacing.md),
                        Dr06EventsTimelineCard(
                          claim: claim,
                          events: bundle.events,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Dr06VehicleCard(claim: claim),
                        const SizedBox(height: AppSpacing.md),
                        _EvidenceSummaryCard(
                          claim: claim,
                          evidence: mergedEvidence,
                          canAdd: canAddEvidence,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Dr06ChatComingSoonCard(claim: claim),
                        const SizedBox(height: AppSpacing.md),
                        _AnswersLinkCard(
                          onTap: () => SchemaAnswerView.showSheet(
                            context,
                            answers: bundle.answers,
                            schema: schema,
                          ),
                        ),
                        if (canWithdraw) ...[
                          const SizedBox(height: AppSpacing.lg),
                          Center(
                            child: TextButton(
                              key: const ValueKey('dr06_withdraw_button'),
                              onPressed: () =>
                                  _handleWithdraw(context, ref, claim),
                              child: Text(
                                l10n?.dr06WithdrawOption ?? 'Withdraw claim',
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleWithdraw(
    BuildContext context,
    WidgetRef ref,
    ClaimSummary claim,
  ) async {
    final l10n = AppLocalizations.of(context);
    final reason = await Pp14WithdrawClaimSheet.show(
      context,
      onConfirm: (selectedReason) => ref
          .read(claimsControllerProvider.notifier)
          .withdrawClaim(claim.id, reason: selectedReason),
    );
    if (reason == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n?.pp14WithdrawnSnackbar ?? 'Claim withdrawn.'),
      ),
    );
  }

  static List<ClaimEvidenceItem> _mergeEvidence(
    List<ClaimEvidenceItem> synced,
    List<ClaimEvidenceItem> optimistic,
  ) {
    if (optimistic.isEmpty) return synced;
    final existingIds = synced.map((e) => e.id).toSet();
    final extra = optimistic
        .where((e) => !existingIds.contains(e.id))
        .toList(growable: false);
    return List<ClaimEvidenceItem>.unmodifiable([...synced, ...extra]);
  }
}

class _AttachRollbackBanner extends StatelessWidget {
  const _AttachRollbackBanner({
    required this.failure,
    required this.onDismiss,
  });

  final Failure failure;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('dr06_attach_rollback_banner'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.error),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n?.dr06AttachRollbackBanner ??
                  'Could not attach photo(s). Removed from claim.',
              style: AppTypography.caption.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close, size: 18, color: AppColors.error),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

class _EvidenceSummaryCard extends StatelessWidget {
  const _EvidenceSummaryCard({
    required this.claim,
    required this.evidence,
    required this.canAdd,
  });

  final ClaimSummary claim;
  final List<ClaimEvidenceItem> evidence;
  final bool canAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final totalCount =
        evidence.isNotEmpty ? evidence.length : claim.evidenceCount;
    final addedLaterCount = evidence.isNotEmpty
        ? evidence.where((e) => e.addedLater).length
        : claim.addedLaterCount;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n?.dr06SectionEvidence ?? 'Attached evidence',
                  style: AppTypography.label,
                ),
              ),
              Text(
                l10n?.dr06PhotosCount(totalCount) ?? '$totalCount photos',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              if (addedLaterCount > 0) ...[
                const SizedBox(width: AppSpacing.xs),
                StatusChip(
                  label: l10n?.dr06AddedLaterCount(addedLaterCount) ??
                      '$addedLaterCount added later',
                  type: StatusChipType.warning,
                ),
              ],
            ],
          ),
          if (evidence.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            ClaimEvidenceStrip(claimId: claim.id, evidence: evidence),
          ],
          if (canAdd) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              key: const ValueKey('dr06_add_documents_btn'),
              onPressed: () =>
                  context.push('/claims/${claim.id}/add-documents'),
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 16),
              label: Text(
                l10n?.dr06AddDocumentsButton ?? 'Add more documents',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnswersLinkCard extends StatelessWidget {
  const _AnswersLinkCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        key: const ValueKey('dr06_answers_card'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.dr06AnswersTitle ?? 'Claim answers',
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      l10n?.dr06AnswersSubtitle ?? 'View what you sent',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dr06Skeleton extends StatelessWidget {
  const _Dr06Skeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: const [
        SkeletonBox(width: double.infinity, height: 110),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(width: double.infinity, height: 180),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(width: double.infinity, height: 88),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(width: double.infinity, height: 88),
      ],
    );
  }
}
