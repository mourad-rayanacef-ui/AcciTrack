import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_formatters.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

class StaffClaimCard extends StatelessWidget {
  const StaffClaimCard({
    required this.claim,
    required this.now,
    required this.onTap,
    this.onTakeCase,
    super.key,
  });

  final ClaimSummary claim;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback? onTakeCase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (statusLabel, statusType) = StaffFormatters.statusBadge(claim, l10n);
    final isAnswerReceived = claim.infoRequest?.status == 'answered';
    final timeRef =
        isAnswerReceived ? claim.statusUpdatedAt : claim.submittedAt;
    final ago = StaffFormatters.relativeAgo(timeRef, now);
    final timeLabel = isAnswerReceived
        ? (l10n?.ad01UpdatedAgo(ago) ?? 'Updated $ago')
        : (l10n?.ad01SentAgo(ago) ?? 'Sent $ago');

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.borderLg,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.borderLg,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: AppRadius.borderLg,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        claim.claimNumber.toLtrIsolate(),
                        style: AppTypography.mono(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusChip(label: statusLabel, type: statusType),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        claim.driverName,
                        style: AppTypography.h3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    PlateBadge(
                      plateNumber: VehicleValidators.formatPlateForDisplay(
                        claim.plateKey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_outlined,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      timeLabel,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    if (claim.addedLaterCount > 0) ...[
                      _MiniTag(
                        label: l10n?.ad01BadgeAddedLater ?? 'Added later',
                        bg: AppColors.warningBg,
                        fg: AppColors.warning,
                      ),
                      const SizedBox(width: 4),
                    ],
                    if (claim.hasInjuries ?? false) ...[
                      _MiniTag(
                        label: l10n?.ad01BadgeInjury ?? 'Injury',
                        bg: AppColors.errorBg,
                        fg: AppColors.error,
                      ),
                      const SizedBox(width: 4),
                    ],
                    if (claim.unreadForStaff > 0)
                      _MiniTag(
                        label: l10n?.ad01BadgeUnread(claim.unreadForStaff) ??
                            '${claim.unreadForStaff} unread',
                        bg: AppColors.infoBg,
                        fg: AppColors.info,
                      ),
                  ],
                ),
                if (onTakeCase != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: l10n?.ad01TakeCaseCta ?? 'Take this case',
                    height: 44,
                    onPressed: onTakeCase,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.badge,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
