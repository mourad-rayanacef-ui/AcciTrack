import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';

class Pp06PermissionSheet extends StatelessWidget {
  const Pp06PermissionSheet({
    required this.onAllow,
    super.key,
    this.onNotNow,
  });

  final VoidCallback onAllow;
  final VoidCallback? onNotNow;

  static Future<bool?> show(
    BuildContext context, {
    required VoidCallback onAllow,
    VoidCallback? onNotNow,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Pp06PermissionSheet(
        onAllow: onAllow,
        onNotNow: onNotNow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BottomSheetScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n?.pp06AllowCameraAccess ?? 'Allow camera access',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),

            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.blue,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Text(
              l10n?.pp06CameraExplanation ??
                  'AcciTrack needs the camera to take evidence photos. '
                      'Nothing is taken unless you press the shutter.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),

            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: l10n?.pp06AllowButton ?? 'Allow camera',
                onPressed: () {
                  Navigator.of(context).pop(true);
                  onAllow();
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
                onNotNow?.call();
              },
              child: Text(
                l10n?.pp06NotNowButton ?? 'Not now',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
