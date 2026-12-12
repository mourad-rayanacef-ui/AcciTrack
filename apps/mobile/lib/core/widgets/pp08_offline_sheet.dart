import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';
import 'package:mobile/features/home/application/emergency_providers.dart';

class Pp08OfflineSheet extends ConsumerWidget {
  const Pp08OfflineSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const Pp08OfflineSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final emergency = ref.watch(emergencyConfigProvider);
    final callLauncher = ref.watch(callLauncherProvider);

    return BottomSheetScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.pp08NoConnectionTitle ?? 'No connection',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFFEF3C7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                color: Color(0xFFD97706),
                size: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.pp08NoConnectionMessage ??
                  'You can keep taking photos and filling your claim. '
                      'Everything is sent when you are online. A tow needs '
                      'a connection, so call for help now:',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _EmergencyCallPill(
                    number: emergency.police,
                    label: l10n?.dr02Police ?? 'Police',
                    onTap: () => callLauncher(emergency.police),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _EmergencyCallPill(
                    number: emergency.gendarmerie,
                    label: l10n?.dr02Gendarmerie ?? 'Gendarmerie',
                    onTap: () => callLauncher(emergency.gendarmerie),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _EmergencyCallPill(
                    number: emergency.civilProtection,
                    label: l10n?.pp08CivilProt ?? 'Civil prot.',
                    onTap: () => callLauncher(emergency.civilProtection),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _EmergencyCallPill(
                    number: emergency.ambulance,
                    label: l10n?.dr02Ambulance ?? 'Ambulance',
                    onTap: () => callLauncher(emergency.ambulance),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: l10n?.pp08OkButton ?? 'OK',
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _EmergencyCallPill extends StatelessWidget {
  const _EmergencyCallPill({
    required this.number,
    required this.label,
    required this.onTap,
  });

  final String number;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              number,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFFDC2626),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  color: AppColors.ink,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
