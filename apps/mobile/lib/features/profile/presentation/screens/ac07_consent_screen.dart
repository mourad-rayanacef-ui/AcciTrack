import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/profile/application/profile_providers.dart';

class Ac07ConsentScreen extends ConsumerStatefulWidget {
  const Ac07ConsentScreen({super.key});

  @override
  ConsumerState<Ac07ConsentScreen> createState() => _Ac07ConsentScreenState();
}

class _Ac07ConsentScreenState extends ConsumerState<Ac07ConsentScreen> {
  bool _agreed = false;
  bool _analyticsConsent = false;

  void _onAccept() {
    final remoteConfig = ref.read(remoteConfigProvider);
    final version = remoteConfig.privacyVersion;

    ref.read(consentStateProvider.notifier)
      ..setAgreedToTerms(agreed: true)
      ..setAnalyticsConsent(analytics: _analyticsConsent);

    ref.read(sessionProvider.notifier).updateProfile(
          consentVersion: version,
        );

    context.go('/profile/setup');
  }

  void _onDecline() {
    ref.read(authFacadeProvider).signOut();
    context.go('/auth');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remoteConfig = ref.watch(remoteConfigProvider);
    final version = remoteConfig.privacyVersion;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ac07Title),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: AppColors.blue.withAlpha(25),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.verified_user_outlined,
                              color: AppColors.blue,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.ac07Title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  l10n.ac07Subtitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.card,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.ac07TermsTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xs / 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: AppRadius.badge,
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Text(
                                    'v$version',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.ac07TermsBody,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textPrimary,
                                    height: 1.5,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      InkWell(
                        onTap: () => setState(() => _agreed = !_agreed),
                        borderRadius: AppRadius.card,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: _agreed,
                                onChanged: (val) =>
                                    setState(() => _agreed = val ?? false),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  l10n.ac07Checkbox,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      InkWell(
                        onTap: () => setState(
                          () => _analyticsConsent = !_analyticsConsent,
                        ),
                        borderRadius: AppRadius.card,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: _analyticsConsent,
                                onChanged: (val) => setState(
                                  () => _analyticsConsent = val ?? false,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'Share anonymous diagnostic data to help '
                                  'improve app reliability (Optional)',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppButton(
                label: l10n.ac07Accept,
                onPressed: _agreed ? _onAccept : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.ac07Decline,
                variant: AppButtonVariant.text,
                onPressed: _onDecline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
