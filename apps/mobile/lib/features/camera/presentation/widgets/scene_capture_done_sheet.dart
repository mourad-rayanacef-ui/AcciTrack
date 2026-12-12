import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';
import 'package:mobile/features/storage/domain/entities/scene_session.dart';

enum SceneCaptureDoneAction {
  startClaimNow,
  later,
}

class SceneCaptureDoneSheet extends StatelessWidget {
  const SceneCaptureDoneSheet({
    required this.photoCount,
    this.session,
    super.key,
  });

  final int photoCount;
  final SceneSession? session;

  static Future<SceneCaptureDoneAction?> show(
    BuildContext context, {
    required int photoCount,
    SceneSession? session,
  }) {
    return showModalBottomSheet<SceneCaptureDoneAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SceneCaptureDoneSheet(
        photoCount: photoCount,
        session: session,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timeStr = session != null
        ? DateFormat('dd MMM yyyy · HH:mm', 'en').format(session!.createdAt)
        : null;
    final hasGps = session?.lat != null && session?.lng != null;
    final gpsStr = hasGps
        ? '${session!.lat!.toStringAsFixed(4)}, '
            '${session!.lng!.toStringAsFixed(4)}'
        : null;

    return BottomSheetScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: Color(0xFF16A34A),
                size: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.dr13SceneSavedTitle ?? 'Scene photos saved',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n?.dr13SceneSavedSubtitle(photoCount) ??
                  '$photoCount photos saved to My Storage on this device.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            if (timeStr != null || gpsStr != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (timeStr != null)
                      Text(
                        timeStr,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    if (gpsStr != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        gpsStr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: l10n?.dr13StartClaimNow ?? 'Start claim now',
              onPressed: () => Navigator.of(context)
                  .pop(SceneCaptureDoneAction.startClaimNow),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n?.dr13Later ?? 'Later',
              variant: AppButtonVariant.secondary,
              onPressed: () =>
                  Navigator.of(context).pop(SceneCaptureDoneAction.later),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
