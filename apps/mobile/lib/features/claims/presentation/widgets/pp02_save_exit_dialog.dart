import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';

enum Pp02Action {
  saveAndExit,
  keepFilling,
  discard,
}

class Pp02SaveExitDialog extends StatelessWidget {
  const Pp02SaveExitDialog({super.key});

  static Future<Pp02Action?> show(BuildContext context) {
    return showDialog<Pp02Action>(
      context: context,
      builder: (_) => const Pp02SaveExitDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.save_outlined,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.pp02Title ?? 'Leave the claim form?',
              textAlign: TextAlign.center,
              style: AppTypography.h3,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n?.pp02Body ??
                  'Your answers are saved on this device. You can continue '
                      'later, within the declaration deadline.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              key: const ValueKey('pp02_save_exit_btn'),
              label: l10n?.pp02SaveExit ?? 'Save and exit',
              onPressed: () =>
                  Navigator.of(context).pop(Pp02Action.saveAndExit),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const ValueKey('pp02_keep_filling_btn'),
              label: l10n?.pp02KeepFilling ?? 'Keep filling',
              variant: AppButtonVariant.outlined,
              onPressed: () =>
                  Navigator.of(context).pop(Pp02Action.keepFilling),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              key: const ValueKey('pp02_discard_btn'),
              onPressed: () => Navigator.of(context).pop(Pp02Action.discard),
              child: Text(
                l10n?.pp02Discard ?? 'Discard this draft',
                style: AppTypography.button.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
