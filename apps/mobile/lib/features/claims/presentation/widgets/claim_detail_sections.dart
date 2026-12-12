import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/core/widgets/stepper_timeline.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/presentation/widgets/claim_list_card.dart';

class Dr06StatusCard extends StatelessWidget {
  const Dr06StatusCard({
    required this.claim,
    required this.now,
    super.key,
  });

  final ClaimSummary claim;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isInfo = claim.status == ClaimStatus.requiresInfo;
    final isApproved = claim.status == ClaimStatus.approved;
    final isRejectedOrWithdrawn = claim.status == ClaimStatus.rejected ||
        claim.status == ClaimStatus.withdrawn;

    final (bgColor, borderColor, chipType) = switch (claim.status) {
      ClaimStatus.requiresInfo => (
          AppColors.warningSurface,
          AppColors.warningLight,
          StatusChipType.warning,
        ),
      ClaimStatus.approved => (
          AppColors.successBg,
          AppColors.success,
          StatusChipType.success,
        ),
      ClaimStatus.rejected || ClaimStatus.withdrawn => (
          AppColors.errorBg,
          AppColors.error,
          StatusChipType.error,
        ),
      _ => (
          AppColors.primarySurface,
          AppColors.primaryLight,
          StatusChipType.info,
        ),
    };

    final daysLeft = claim.deadlineAt?.difference(now).inDays;
    final showDeadline = claim.status != ClaimStatus.closed &&
        claim.status != ClaimStatus.withdrawn &&
        (claim.declaredLate || (daysLeft != null && daysLeft >= 0));

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusChip(
                label: claimStatusLabel(claim.status, l10n),
                type: chipType,
              ),
              if (showDeadline)
                Container(
                  key: const ValueKey('dr06_deadline_chip'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: claim.declaredLate
                        ? AppColors.errorBg
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: claim.declaredLate
                          ? AppColors.error
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    claim.declaredLate
                        ? (l10n?.dr06DeclaredLate ??
                            'Declared after 7-day deadline')
                        : (l10n?.dr06DeadlineRemaining(daysLeft!) ??
                            '$daysLeft days left to declare'),
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: claim.declaredLate
                          ? AppColors.error
                          : AppColors.ink,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _headline(claim, l10n),
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
              color: isRejectedOrWithdrawn
                  ? AppColors.error
                  : isApproved
                      ? AppColors.success
                      : AppColors.ink,
            ),
          ),
          if (isInfo) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              claim.infoRequest?.message.isNotEmpty ?? false
                  ? claim.infoRequest!.message
                  : 'The adjuster requires additional information or photos.',
              style: AppTypography.caption.copyWith(
                color: AppColors.warningDark,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n?.dr06InfoReplyButton ?? 'Reply now',
              onPressed: () => context.push('/claims/${claim.id}/info-request'),
            ),
          ] else if (claim.officeVisit != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n?.dr06OfficeVisitBanner ?? 'Office visit scheduled',
              style: AppTypography.caption.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n?.dr06OfficeVisitButton ?? 'View appointment',
              variant: AppButtonVariant.outlined,
              onPressed: () => context.push('/claims/${claim.id}/office-visit'),
            ),
          ],
        ],
      ),
    );
  }

  String _headline(ClaimSummary claim, AppLocalizations? l10n) {
    return switch (claim.status) {
      ClaimStatus.requiresInfo =>
        l10n?.dr06InfoRequestedBanner ??
            'Action required: Additional information requested',
      ClaimStatus.approved => l10n?.dr05StatusApproved ?? 'Approved',
      ClaimStatus.rejected =>
        claim.decision?.note ?? l10n?.dr05StatusRejected ?? 'Rejected',
      ClaimStatus.withdrawn => l10n?.dr05StatusWithdrawn ?? 'Withdrawn',
      ClaimStatus.closed => l10n?.dr05StatusClosed ?? 'Closed',
      ClaimStatus.underReview =>
        l10n?.dr05StatusUnderReview ?? 'In review',
      ClaimStatus.awaitingReview =>
        l10n?.dr05StatusAwaitingReview ?? 'New',
      _ => l10n?.dr05StatusSubmitted ?? 'Submitted',
    };
  }
}

class Dr06EventsTimelineCard extends StatelessWidget {
  const Dr06EventsTimelineCard({
    required this.claim,
    required this.events,
    super.key,
  });

  final ClaimSummary claim;
  final List<ClaimEvent> events;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentStep = switch (claim.status) {
      ClaimStatus.submitted => 0,
      ClaimStatus.awaitingReview || ClaimStatus.underReview => 1,
      ClaimStatus.requiresInfo => 2,
      ClaimStatus.approved ||
      ClaimStatus.rejected ||
      ClaimStatus.closed ||
      ClaimStatus.withdrawn =>
        3,
      _ => 0,
    };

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
          Text(
            l10n?.dr06TimelineTitle ?? 'Status timeline',
            style: AppTypography.label,
          ),
          const SizedBox(height: AppSpacing.xs),
          StepperTimeline(
            totalSteps: 4,
            currentStep: currentStep,
          ),
          if (events.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < events.length; i++)
              _EventRow(
                event: events[i],
                isLast: i == events.length - 1,
                l10n: l10n,
              ),
          ],
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({
    required this.event,
    required this.isLast,
    required this.l10n,
  });

  final ClaimEvent event;
  final bool isLast;
  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    final algiersTime = event.at.toUtc().add(const Duration(hours: 1));
    final mm = algiersTime.month.toString().padLeft(2, '0');
    final dd = algiersTime.day.toString().padLeft(2, '0');
    final hh = algiersTime.hour.toString().padLeft(2, '0');
    final min = algiersTime.minute.toString().padLeft(2, '0');

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 5),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _eventLabel(event.type, l10n),
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '$dd/$mm · $hh:$min',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _eventLabel(String type, AppLocalizations? l10n) {
    return switch (type) {
      'claim_submitted' => l10n?.dr06EventSubmitted ?? 'Claim sent',
      'claim_awaiting_review' =>
        l10n?.dr06EventAwaitingReview ?? 'Received by insurer',
      'claim_under_review' => l10n?.dr06EventUnderReview ?? 'Under review',
      'claim_requires_info' =>
        l10n?.dr06EventRequiresInfo ?? 'Information requested',
      'claim_approved' => l10n?.dr06EventApproved ?? 'Approved',
      'claim_rejected' => l10n?.dr06EventRejected ?? 'Rejected',
      'claim_closed' => l10n?.dr06EventClosed ?? 'Closed',
      'claim_withdrawn' => l10n?.dr06EventWithdrawn ?? 'Withdrawn',
      'evidence_added' =>
        l10n?.dr06EventEvidenceAdded ?? 'Document added later',
      'evidence_hash_mismatch' =>
        l10n?.dr06EventIntegrityMismatch ?? 'Photo check flagged',
      _ => type,
    };
  }
}

class Dr06VehicleCard extends StatelessWidget {
  const Dr06VehicleCard({required this.claim, super.key});

  final ClaimSummary claim;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
          Text(
            l10n?.dr06SectionVehicle ?? 'Vehicle & Insurance',
            style: AppTypography.label,
          ),
          const SizedBox(height: AppSpacing.xs),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              claim.plateKey.isNotEmpty
                  ? '${claim.vehicleLabel} · ${claim.plateKey}'
                  : claim.vehicleLabel,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${claim.insurerId.toUpperCase()} · ${claim.branchId}',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class Dr06ChatComingSoonCard extends StatelessWidget {
  const Dr06ChatComingSoonCard({required this.claim, super.key});

  final ClaimSummary claim;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                  l10n?.dr06SectionChat ?? 'Adjuster discussion',
                  style: AppTypography.label,
                ),
              ),
              StatusChip(
                label: l10n?.dr06ChatComingSoon ?? 'Coming soon',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n?.dr06ChatComingSoonSubtitle ??
                'Direct adjuster messaging will be available in the next '
                    'update.',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n?.dr06OpenChatButton ?? 'Open chat',
            variant: AppButtonVariant.outlined,
          ),
        ],
      ),
    );
  }
}
