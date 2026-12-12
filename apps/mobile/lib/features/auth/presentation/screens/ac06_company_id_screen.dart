import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/rate_limit/cooldown_gate.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/shared/domain/user_role.dart';

class Ac06CompanyIdScreen extends ConsumerStatefulWidget {
  const Ac06CompanyIdScreen({super.key});

  @override
  ConsumerState<Ac06CompanyIdScreen> createState() =>
      _Ac06CompanyIdScreenState();
}

class _Ac06CompanyIdScreenState extends ConsumerState<Ac06CompanyIdScreen> {
  final _idController = TextEditingController();
  final _codeController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  late final CooldownGate _attemptGate;

  @override
  void initState() {
    super.initState();
    _attemptGate = CooldownGate(
      cooldown: Duration.zero,
      windowDuration: const Duration(minutes: 5),
    );
  }

  @override
  void dispose() {
    _idController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _showForgotCodeDialog() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.ac06ForgotCode,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.ac06ForgotCodeBody,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.commonClose,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleSignIn() async {
    final l10n = AppLocalizations.of(context)!;
    final rawId = _idController.text.trim();
    final accessCode = _codeController.text.trim();

    if (rawId.isEmpty || rawId.contains('@')) {
      setState(() {
        _errorMessage = l10n.ac06InvalidId;
      });
      return;
    }

    if (accessCode.isEmpty) {
      setState(() {
        _errorMessage = l10n.errorValidation;
      });
      return;
    }

    if (!_attemptGate.canAttempt) {
      setState(() {
        _errorMessage = l10n.errorRateLimited;
      });
      return;
    }

    _attemptGate.recordAttempt();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final facade = ref.read(authFacadeProvider);
    final result = await facade.signInWithCompanyId(
      companyId: rawId,
      accessCode: accessCode,
    );

    if (!mounted) return;

    result.when(
      ok: (user) {
        setState(() {
          _isLoading = false;
        });
        switch (user.role) {
          case UserRole.adjuster:
            context.go('/staff/queue');
          case UserRole.admin:
          case UserRole.platformAdmin:
            context.go('/admin/stats');
          case UserRole.towDriver:
            context.go('/tow-op/jobs');
          case UserRole.driver:
            context.go('/home');
        }
      },
      err: (failure) {
        setState(() {
          _isLoading = false;
          if (failure is ValidationFailure) {
            _errorMessage = l10n.ac06InvalidId;
          } else if (failure is NetworkFailure) {
            _errorMessage = l10n.errorNetwork;
          } else if (failure.code == 'invalid_credentials' ||
              failure.code == 'user-not-found' ||
              failure.code == 'wrong-password' ||
              failure.code == 'invalid-credential') {
            _errorMessage = l10n.errorValidation;
          } else {
            _errorMessage = l10n.errorStateDefaultSubtitle;
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.ac06Title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.ac06Subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _idController,
                label: l10n.ac06IdLabel,
                hintText: l10n.ac06IdHint,
                errorText: _errorMessage,
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _codeController,
                label: l10n.ac06CodeLabel,
                hintText: l10n.ac06CodeHint,
                obscureText: true,
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _showForgotCodeDialog,
                  child: Text(
                    l10n.ac06ForgotCode,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.ac06SignIn,
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _handleSignIn,
              ),
              const Spacer(),
              AppButton(
                label: l10n.ac06UsePhone,
                variant: AppButtonVariant.text,
                onPressed: () => context.push('/auth/phone'),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
