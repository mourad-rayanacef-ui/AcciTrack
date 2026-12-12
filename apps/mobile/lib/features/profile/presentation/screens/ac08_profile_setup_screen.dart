import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/profile/application/profile_providers.dart';
import 'package:mobile/features/settings/application/settings_providers.dart';
import 'package:mobile/shared/domain/user_role.dart';

class Ac08ProfileSetupScreen extends ConsumerStatefulWidget {
  const Ac08ProfileSetupScreen({super.key});

  @override
  ConsumerState<Ac08ProfileSetupScreen> createState() =>
      _Ac08ProfileSetupScreenState();
}

class _Ac08ProfileSetupScreenState
    extends ConsumerState<Ac08ProfileSetupScreen> {
  final _nameController = TextEditingController();
  String _selectedLang = 'ar';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final name = _nameController.text.trim();
    final l10n = AppLocalizations.of(context)!;

    if (name.length < 2) {
      setState(() {
        _errorMessage = l10n.ac08InvalidName;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final remoteConfig = ref.read(remoteConfigProvider);
    final consentState = ref.read(consentStateProvider);
    final repo = ref.read(profileRepositoryProvider);

    final result = await repo.completeProfile(
      consentVersion: remoteConfig.privacyVersion,
      fullName: name,
      preferredLanguage: _selectedLang,
      analyticsConsent: consentState.analyticsConsent,
    );

    if (!mounted) return;

    if (result.isOk) {
      ref.read(sessionProvider.notifier).updateProfile(
            displayName: name,
            consentVersion: remoteConfig.privacyVersion,
            hasCompletedProfile: true,
          );
      final currentPhone = ref.read(authRepositoryProvider).currentUser?.phone;
      unawaited(
        ref.read(userProfileProvider.notifier).updateProfile(
              name: name,
              phone: (currentPhone != null && currentPhone.isNotEmpty)
                  ? currentPhone
                  : null,
            ),
      );
      final role = ref.read(sessionProvider).role;
      final roleHome = switch (role) {
        UserRole.driver => '/home',
        UserRole.adjuster => '/staff/queue',
        UserRole.towDriver => '/tow-op/jobs',
        UserRole.admin || UserRole.platformAdmin => '/admin/stats',
      };
      context.go(roleHome);
    } else {
      setState(() {
        _isLoading = false;
        final failure = (result as Err).failure;
        debugPrint('[AC-08] completeProfile failed with failure: $failure');
        _errorMessage = switch (failure) {
          ValidationFailure() => l10n.ac08InvalidName,
          NetworkFailure() => l10n.errorNetwork,
          RateLimitedFailure() => l10n.errorRateLimited,
          NotFoundFailure() => 'Service indisponible (relancer le serveur)',
          PermissionFailure() => 'Accès non autorisé pour ce compte',
          UnauthenticatedFailure() =>
            'Session expirée, veuillez vous reconnecter',
          UnknownFailure(message: final msg) =>
            msg != null && msg.isNotEmpty ? msg : failure.code,
          _ => failure.code,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final langOptions = [
      ('ar', 'العربية'),
      ('fr', 'Français'),
      ('en', 'English'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ac08Title),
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
                      Text(
                        l10n.ac08Title,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.ac08Subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppTextField(
                        controller: _nameController,
                        label: l10n.ac08NameLabel,
                        hint: l10n.ac08NameHint,
                        errorText: _errorMessage,
                        prefixIcon: const Icon(Icons.person_outline),
                        onChanged: (_) {
                          if (_errorMessage != null) {
                            setState(() => _errorMessage = null);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        l10n.ac08LangLabel,
                        style:
                            Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: langOptions.map((opt) {
                          final isSelected = _selectedLang == opt.$1;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs / 2,
                              ),
                              child: ChoiceChip(
                                label: Center(child: Text(opt.$2)),
                                selected: isSelected,
                                onSelected: (_) {
                                  setState(() => _selectedLang = opt.$1);
                                },
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              AppButton(
                label: l10n.ac08Continue,
                isLoading: _isLoading,
                onPressed: _onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
