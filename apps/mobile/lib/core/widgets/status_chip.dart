import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';

enum StatusChipType {
  info,
  success,
  warning,
  error,
  neutral,
}

class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.label,
    super.key,
    this.type = StatusChipType.info,
    this.icon,
  });

  final String label;
  final StatusChipType type;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, textColor, borderColor) = switch (type) {
      StatusChipType.info => (
          AppColors.infoBg,
          AppColors.info,
          AppColors.infoBorder
        ),
      StatusChipType.success => (
          AppColors.successBg,
          AppColors.success,
          AppColors.successBorder
        ),
      StatusChipType.warning => (
          AppColors.warningBg,
          AppColors.warning,
          AppColors.warningBorder
        ),
      StatusChipType.error => (
          AppColors.errorBg,
          AppColors.error,
          AppColors.errorBorder
        ),
      StatusChipType.neutral => (
          AppColors.neutralBg,
          AppColors.neutral,
          AppColors.neutralBorder
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.badge,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
