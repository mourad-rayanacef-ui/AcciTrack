import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_typography.dart';

class PlateBadge extends StatelessWidget {
  const PlateBadge({
    required this.plateNumber,
    super.key,
    this.isCommercial = false,
  });

  final String plateNumber;
  final bool isCommercial;

  @override
  Widget build(BuildContext context) {

    final isolatedText = plateNumber.toLtrIsolate();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isCommercial ? const Color(0xFFFEF3C7) : AppColors.surface,
        borderRadius: AppRadius.badge,
        border: Border.all(
          color: isCommercial ? const Color(0xFFF59E0B) : AppColors.ink,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsetsDirectional.only(end: 6),
            decoration: const BoxDecoration(
              color: Color(0xFF166534),
              shape: BoxShape.circle,
            ),
          ),
          Text(
            isolatedText,
            style: AppTypography.mono(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
