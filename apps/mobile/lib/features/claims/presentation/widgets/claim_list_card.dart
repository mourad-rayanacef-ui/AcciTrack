import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/claims/application/claim_submission_facade.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/application/submission_progress_provider.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';

class Dr05ClaimCard extends ConsumerWidget {
  const Dr05ClaimCard({required this.claim, super.key});

  final ClaimSummary claim;

  static const double cardExtent = 128;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.read(clockProvider).now();
    final statusType = switch (claim.status) {
      ClaimStatus.approved => StatusChipType.success,
      ClaimStatus.rejected || ClaimStatus.withdrawn => StatusChipType.error,
      ClaimStatus.requiresInfo => StatusChipType.warning,
      _ => StatusChipType.info,
    };

    final daysLeft = claim.deadlineAt?.difference(now).inDays;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          key: ValueKey('dr05_claim_${claim.id}'),
          onTap: () => context.push('/claims/${claim.id}'),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          claim.claimNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.h4.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    StatusChip(
                      label: claimStatusLabel(claim.status, l10n),
                      type: statusType,
                    ),
                  ],
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    claim.plateKey.isNotEmpty
                        ? '${claim.vehicleLabel} · ${claim.plateKey}'
                        : claim.vehicleLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 13,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      claim.submittedAt.toIso8601String().substring(0, 10),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    if (claim.declaredLate)
                      _BadgePill(
                        label: l10n?.dr05DeclaredLateBadge ?? 'Declared late',
                        bg: AppColors.errorBg,
                        fg: AppColors.error,
                      )
                    else if (daysLeft != null &&
                        daysLeft > 0 &&
                        claim.status != ClaimStatus.closed &&
                        claim.status != ClaimStatus.withdrawn)
                      _BadgePill(
                        label: l10n?.dr05DeadlineDays(daysLeft) ??
                            '$daysLeft days left to declare',
                        bg: AppColors.warningSurface,
                        fg: AppColors.warningDark,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Dr05QueuedCard extends ConsumerWidget {
  const Dr05QueuedCard({required this.item, super.key});

  final SubmissionProgress item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isBlocked = item.status == SubmissionStatus.entitlementBlocked ||
        item.status == SubmissionStatus.failed;
    final isEntitlement = item.status == SubmissionStatus.entitlementBlocked;

    return Container(
      key: ValueKey('dr05_queued_${item.draftId}'),
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: isBlocked ? AppColors.error : AppColors.warning,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isEntitlement
                      ? (l10n?.pp05EntitlementBlockedTitle ??
                          'Subscription required to submit')
                      : item.status == SubmissionStatus.queuedOffline
                          ? (l10n?.pp05QueuedTitle ?? 'Claim queued offline')
                          : (l10n?.pp05SendingTitle ??
                              'Sending your claim...'),
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isBlocked ? AppColors.error : AppColors.textPrimary,
                  ),
                ),
              ),
              StatusChip(
                label: isEntitlement
                    ? (l10n?.dr05EntitlementBadge ?? 'Subscription required')
                    : '${item.uploadedCount}/${item.totalUploads}',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            isEntitlement
                ? (l10n?.pp05EntitlementBlockedBody ??
                    'Your draft and photos remain safely saved in the queue. '
                        'Once your plan is active, tap Retry to send.')
                : (l10n?.pp05UploadProgress(
                      item.uploadedCount,
                      item.totalUploads,
                    ) ??
                    '${item.uploadedCount} of ${item.totalUploads} '
                        'photos uploaded'),
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (isBlocked) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                key: ValueKey('dr05_retry_${item.draftId}'),
                onPressed: () => unawaited(
                  ref
                      .read(claimSubmissionFacadeProvider)
                      .retrySubmission(item.draftId),
                ),
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(l10n?.pp05RetryButton ?? 'Retry'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class Dr05DraftCard extends StatelessWidget {
  const Dr05DraftCard({required this.summary, super.key});

  final DraftCardSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final daysLeft = summary.daysLeft;
    final draft = summary.draft;
    final hh = draft.updatedAt.hour.toString().padLeft(2, '0');
    final mm = draft.updatedAt.minute.toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: InkWell(
        key: ValueKey('dr05_draft_${draft.id}'),
        onTap: () => context.push('/claims/draft/${draft.id}'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n?.dr05DraftStep(summary.step) ??
                        'Step ${summary.step} of ${summary.totalSteps}',
                    style: AppTypography.h4.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  StatusChip(
                    label: l10n?.dr05DraftResume ?? 'Continue draft',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                summary.vehicleLabel ??
                    l10n?.dr01DraftTitle ??
                    'Collision with a vehicle',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Text(
                    l10n?.dr01SavedAt('$hh:$mm') ??
                        'Saved on this device at $hh:$mm',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  if (daysLeft != null)
                    _BadgePill(
                      label: daysLeft < 0
                          ? (l10n?.pp01DeadlineExpired(daysLeft.abs()) ??
                              '${daysLeft.abs()}d overdue')
                          : (l10n?.dr05DeadlineDays(daysLeft) ??
                              '$daysLeft days left to declare'),
                      bg: daysLeft < 0
                          ? AppColors.errorBg
                          : AppColors.warningSurface,
                      fg: daysLeft < 0
                          ? AppColors.error
                          : AppColors.warningDark,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }
}

String claimStatusLabel(ClaimStatus status, AppLocalizations? l10n) {
  return switch (status) {
    ClaimStatus.submitted => l10n?.dr05StatusSubmitted ?? 'Submitted',
    ClaimStatus.awaitingReview => l10n?.dr05StatusAwaitingReview ?? 'New',
    ClaimStatus.underReview => l10n?.dr05StatusUnderReview ?? 'In review',
    ClaimStatus.requiresInfo =>
      l10n?.dr05StatusRequiresInfo ?? 'Information requested',
    ClaimStatus.approved => l10n?.dr05StatusApproved ?? 'Approved',
    ClaimStatus.rejected => l10n?.dr05StatusRejected ?? 'Rejected',
    ClaimStatus.closed => l10n?.dr05StatusClosed ?? 'Closed',
    ClaimStatus.withdrawn => l10n?.dr05StatusWithdrawn ?? 'Withdrawn',
    ClaimStatus.draft => l10n?.dr05StatusDraft ?? 'Draft',
  };
}
