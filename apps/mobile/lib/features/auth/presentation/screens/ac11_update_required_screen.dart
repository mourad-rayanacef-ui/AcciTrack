import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';

class Ac11UpdateRequiredScreen extends StatelessWidget {
  const Ac11UpdateRequiredScreen({
    super.key,
    this.isMaintenance = false,
  });

  final bool isMaintenance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = GoRouterState.of(context);
    final reason = state.uri.queryParameters['reason'];
    final effectiveIsMaintenance = isMaintenance || reason == 'maintenance';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: effectiveIsMaintenance
                        ? AppColors.warningBg
                        : AppColors.infoBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: effectiveIsMaintenance
                          ? AppColors.warningBorder
                          : AppColors.infoBorder,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    effectiveIsMaintenance
                        ? Icons.build_outlined
                        : Icons.system_update_outlined,
                    color: effectiveIsMaintenance
                        ? AppColors.warning
                        : AppColors.info,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                effectiveIsMaintenance
                    ? l10n.ac11MaintenanceTitle
                    : l10n.ac11UpdateTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                effectiveIsMaintenance
                    ? l10n.ac11MaintenanceSubtitle
                    : l10n.ac11UpdateSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.ac11VersionLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              AppButton(
                label: effectiveIsMaintenance
                    ? l10n.ac11ActionContact
                    : l10n.ac11ActionUpdate,
                onPressed: () {},
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.dr02Title,
                variant: AppButtonVariant.secondary,
                icon: Icons.emergency_outlined,
                onPressed: () => context.push('/emergency'),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
