import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/settings/application/settings_providers.dart';

class Ac05CodeScreen extends ConsumerStatefulWidget {
  const Ac05CodeScreen({
    super.key,
    this.autoStartTimer = true,
  });

  final bool autoStartTimer;

  @override
  ConsumerState<Ac05CodeScreen> createState() => _Ac05CodeScreenState();
}

class _Ac05CodeScreenState extends ConsumerState<Ac05CodeScreen> {
  final _codeController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _timer;
  int _secondsLeft = 60;

  @override
  void initState() {
    super.initState();
    if (widget.autoStartTimer) {
      _startCountdown();
    }
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() {
      _secondsLeft = 60;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _secondsLeft = 0;
        });
      } else {
        setState(() {
          _secondsLeft--;
        });
      }
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    final code = _codeController.text.trim();
    if (code.length < 6 || _isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final facade = ref.read(authFacadeProvider);
    final result = await facade.verifySmsCode(code);

    if (!mounted) return;

    result.when(
      ok: (user) {
        setState(() {
          _isLoading = false;
        });
        if (user.phone != null && user.phone!.isNotEmpty) {
          final displayName = user.displayName;
          final validName = (displayName != null && displayName.isNotEmpty)
              ? displayName
              : null;
          unawaited(
            ref.read(userProfileProvider.notifier).updateProfile(
                  phone: user.phone,
                  name: validName,
                ),
          );
        }
        if (!user.hasCompletedProfile || user.consentVersion == 0) {
          context.go('/consent');
        } else {
          context.go('/home');
        }
      },
      err: (failure) {
        setState(() {
          _isLoading = false;
          final wrongAttempts = facade.wrongCodeAttempts;
          if (wrongAttempts >= 5) {
            _errorMessage =
                AppLocalizations.of(context)!.ac05TooManyAttempts;
            Future.delayed(const Duration(milliseconds: 1500), () {
              if (mounted) context.pop();
            });
          } else {
            final remaining = 5 - wrongAttempts;
            _errorMessage =
                AppLocalizations.of(context)!.ac05InvalidCode(remaining);
          }
        });
      },
    );
  }

  Future<void> _handleResend() async {
    final facade = ref.read(authFacadeProvider);
    final phone = facade.currentPhone;
    if (phone == null) {
      context.pop();
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await facade.sendVerificationCode(phone);

    if (!mounted) return;

    result.when(
      ok: (_) {
        setState(() {
          _isLoading = false;
        });
        _startCountdown();
      },
      err: (failure) {
        setState(() {
          _isLoading = false;
          if (failure is RateLimitedFailure) {
            _errorMessage = AppLocalizations.of(context)!
                .ac04CooldownMessage(failure.retryAfter.inSeconds);
          } else {
            _errorMessage = failure.code;
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final facade = ref.watch(authFacadeProvider);
    final phoneDisplay = facade.currentPhone ?? '';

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
                l10n.ac05Title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.ac05Subtitle(phoneDisplay),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _codeController,
                label: l10n.ac05CodeLabel,
                hintText: '123456',
                keyboardType: TextInputType.number,
                errorText: _errorMessage,
                onChanged: (val) {
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                  if (val.trim().length == 6) {
                    _handleVerify();
                  }
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(l10n.ac05ChangePhone),
                  ),
                  if (_secondsLeft > 0)
                    Text(
                      l10n.ac05ResendIn(_secondsLeft),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    )
                  else
                    TextButton(
                      onPressed: _isLoading ? null : _handleResend,
                      child: Text(l10n.ac05ResendCode),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.ac05Verify,
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _handleVerify,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
