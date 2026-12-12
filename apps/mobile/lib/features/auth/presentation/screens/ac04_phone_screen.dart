import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/utils/dz_phone.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/settings/application/settings_providers.dart';

class Ac04PhoneScreen extends ConsumerStatefulWidget {
  const Ac04PhoneScreen({super.key});

  @override
  ConsumerState<Ac04PhoneScreen> createState() => _Ac04PhoneScreenState();
}

class _Ac04PhoneScreenState extends ConsumerState<Ac04PhoneScreen> {
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _timer;
  int _cooldownSeconds = 0;

  @override
  void initState() {
    super.initState();
    _checkCooldown();
  }

  void _checkCooldown() {
    final facade = ref.read(authFacadeProvider);
    if (!facade.canResend) {
      setState(() {
        _cooldownSeconds = facade.remainingCooldown.inSeconds;
      });
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() {
          _cooldownSeconds = 0;
        });
      } else {
        setState(() {
          _cooldownSeconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    final rawPhone = _phoneController.text.trim();
    if (!DzPhone.isValid(rawPhone)) {
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.ac04InvalidPhone;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final facade = ref.read(authFacadeProvider);
    final result = await facade.sendVerificationCode(rawPhone);

    if (!mounted) return;

    result.when(
      ok: (_) {
        setState(() {
          _isLoading = false;
        });
        final formattedPhone = DzPhone.format(rawPhone);
        unawaited(
          ref.read(userProfileProvider.notifier).updateProfile(
                phone: formattedPhone,
              ),
        );
        context.push('/auth/code');
      },
      err: (failure) {
        setState(() {
          _isLoading = false;
          if (failure is RateLimitedFailure) {
            _cooldownSeconds = failure.retryAfter.inSeconds;
            _errorMessage = AppLocalizations.of(context)!
                .ac04CooldownMessage(_cooldownSeconds);
            _startTimer();
          } else if (failure is NetworkFailure) {
            _errorMessage = AppLocalizations.of(context)!.errorNetwork;
          } else {
            _errorMessage = AppLocalizations.of(context)!.errorUnknown;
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
                l10n.ac04Title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.ac04Subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _phoneController,
                label: l10n.ac04PhoneLabel,
                hintText: l10n.ac04PhoneHint,
                keyboardType: TextInputType.phone,
                prefixIcon: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🇩🇿', style: TextStyle(fontSize: 20)),
                      SizedBox(width: AppSpacing.xs),
                      Text(
                        '+213',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Text('|', style: TextStyle(color: AppColors.border)),
                    ],
                  ),
                ),
                errorText: _errorMessage,
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                },
              ),
              if (_cooldownSeconds > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.ac04CooldownMessage(_cooldownSeconds),
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.ac04SendCode,
                isLoading: _isLoading,
                onPressed:
                    _isLoading || _cooldownSeconds > 0 ? null : _handleSendCode,
              ),
              const Spacer(),
              AppButton(
                label: l10n.ac04UseCompanyId,
                variant: AppButtonVariant.text,
                onPressed: () => context.push('/auth/company-id'),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
