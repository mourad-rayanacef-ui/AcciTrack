import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';

class DeadlineStrip extends StatelessWidget {
  const DeadlineStrip({
    required this.daysLeft,
    super.key,
  });

  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isExpired = daysLeft < 0;
    final isUrgent = daysLeft <= 2;

    final bgColor = isExpired
        ? AppColors.errorBg
        : isUrgent
            ? AppColors.warningSurface
            : AppColors.primarySurface;
    final fgColor = isExpired
        ? AppColors.error
        : isUrgent
            ? AppColors.warningDark
            : AppColors.primaryDark;

    final label = isExpired
        ? (l10n?.pp01DeadlineExpired(daysLeft.abs()) ??
            'Declaration deadline passed (${daysLeft.abs()}d overdue)')
        : (l10n?.pp01DeadlineDaysLeft(daysLeft) ??
            (daysLeft == 0
                ? 'Last day to declare'
                : daysLeft == 1
                    ? '1 day left to declare'
                    : '$daysLeft days left to declare'));

    return Container(
      key: const ValueKey('pp01_deadline_strip'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(
            isExpired ? Icons.warning_amber_rounded : Icons.schedule,
            size: 18,
            color: fgColor,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: fgColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
