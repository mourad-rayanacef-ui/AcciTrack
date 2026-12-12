import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';

class Pp11DeleteStoredDialog extends StatelessWidget {
  const Pp11DeleteStoredDialog({
    required this.onConfirm,
    this.isUsed = false,
    super.key,
  });

  final VoidCallback onConfirm;
  final bool isUsed;

  static Future<bool?> show(
    BuildContext context, {
    required VoidCallback onConfirm,
    bool isUsed = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => Pp11DeleteStoredDialog(
        onConfirm: onConfirm,
        isUsed: isUsed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subtitle = isUsed
        ? (l10n?.pp11UsedWarning ??
            'This photo is attached to a draft or claim. '
                'Deleting it will remove the attachment too.')
        : (l10n?.pp11DeleteSubtitle ??
            'It will be removed from My storage for good. '
                'This photo is not used in any claim.');

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheet,
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.image_outlined,
                color: Color(0xFFDC2626),
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.pp11DeleteTitle ?? 'Delete this photo?',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: l10n?.pp11DeletePhoto ?? 'Delete photo',
              variant: AppButtonVariant.danger,
              onPressed: () {
                Navigator.of(context).pop(true);
                onConfirm();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n?.pp11KeepIt ?? 'Keep it',
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
