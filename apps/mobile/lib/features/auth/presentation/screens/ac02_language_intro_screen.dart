import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';

class Ac02LanguageIntroScreen extends ConsumerWidget {
  const Ac02LanguageIntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.ac02LanguageTitle,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.ac02LanguageSubtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  _buildLangOption(
                    label: 'العربية',
                    code: 'ar',
                    isSelected: currentLocale.languageCode == 'ar',
                    onTap: () {
                      ref
                          .read(localeControllerProvider.notifier)
                          .switchToArabic();
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildLangOption(
                    label: 'Français',
                    code: 'fr',
                    isSelected: currentLocale.languageCode == 'fr',
                    onTap: () {
                      ref
                          .read(localeControllerProvider.notifier)
                          .switchToFrench();
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildLangOption(
                    label: 'English',
                    code: 'en',
                    isSelected: currentLocale.languageCode == 'en',
                    onTap: () {
                      ref
                          .read(localeControllerProvider.notifier)
                          .switchToEnglish();
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const Divider(color: AppColors.divider),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ListView(
                  children: [
                    _buildFeatureCard(
                      icon: Icons.assignment_outlined,
                      title: l10n.ac02Feature1Title,
                      subtitle: l10n.ac02Feature1Subtitle,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildFeatureCard(
                      icon: Icons.camera_alt_outlined,
                      title: l10n.ac02Feature2Title,
                      subtitle: l10n.ac02Feature2Subtitle,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildFeatureCard(
                      icon: Icons.timeline_outlined,
                      title: l10n.ac02Feature3Title,
                      subtitle: l10n.ac02Feature3Subtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.ac02Continue,
                onPressed: () {
                  ref.read(sessionProvider.notifier).completeOnboarding();
                  context.go('/auth');
                },
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLangOption({
    required String label,
    required String code,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.blue : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.blue : AppColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.blueLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.blue, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
