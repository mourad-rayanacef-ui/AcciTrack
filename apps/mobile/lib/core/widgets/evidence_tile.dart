import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';

class EvidenceTile extends StatelessWidget {
  const EvidenceTile({
    required this.title,
    super.key,
    this.subtitle,
    this.timestamp,
    this.hasGps = false,
    this.isCaptured = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? timestamp;
  final bool hasGps;
  final bool isCaptured;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final previewBg =
        isCaptured ? AppColors.blueLight : AppColors.surfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: isCaptured ? AppColors.blue : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: previewBg,
                borderRadius: AppRadius.borderMd,
              ),
              child: Icon(
                isCaptured ? Icons.image_rounded : Icons.camera_alt_outlined,
                color: isCaptured ? AppColors.blue : AppColors.textMuted,
                size: 28,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (timestamp != null || hasGps) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (timestamp != null) ...[
                          const Icon(
                            Icons.access_time,
                            size: 12,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            timestamp!,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (hasGps)
                          const Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 12,
                                color: AppColors.success,
                              ),
                              SizedBox(width: 2),
                              Text(
                                'GPS',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              isCaptured ? Icons.check_circle : Icons.chevron_right,
              color: isCaptured ? AppColors.success : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
