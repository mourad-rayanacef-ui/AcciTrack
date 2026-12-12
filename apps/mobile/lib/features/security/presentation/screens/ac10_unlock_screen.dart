import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/features/security/application/app_lock_providers.dart';

class Ac10UnlockScreen extends ConsumerStatefulWidget {
  const Ac10UnlockScreen({super.key});

  @override
  ConsumerState<Ac10UnlockScreen> createState() => _Ac10UnlockScreenState();
}

class _Ac10UnlockScreenState extends ConsumerState<Ac10UnlockScreen> {
  String _pin = '';
  String? _errorMessage;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startCountdownTimerIfNeeded();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryBiometrics();
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdownTimerIfNeeded() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        final clock = ref.read(clockProvider);
        final state = ref.read(appLockProvider);
        if (state.isLockedOut(clock.now())) {
          setState(() {});
        } else {
          timer.cancel();
          setState(() {
            _errorMessage = null;
          });
        }
      }
    });
  }

  Future<void> _tryBiometrics() async {
    final state = ref.read(appLockProvider);
    final clock = ref.read(clockProvider);
    if (!state.isLockedOut(clock.now()) &&
        state.canUseBiometrics &&
        state.biometricsEnabled) {
      final notifier = ref.read(appLockProvider.notifier);
      final res = await notifier.unlockWithBiometrics();
      if (res.isOk && mounted) {
        _navigateAfterUnlock();
      }
    }
  }

  void _onDigitPressed(String digit) {
    final clock = ref.read(clockProvider);
    final state = ref.read(appLockProvider);
    if (state.isLockedOut(clock.now())) return;
    if (_pin.length >= 4) return;

    setState(() {
      _errorMessage = null;
      _pin += digit;
    });

    if (_pin.length == 4) {
      _verifyPin();
    }
  }

  void _onDeletePressed() {
    if (_pin.isNotEmpty) {
      setState(() {
        _errorMessage = null;
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  Future<void> _verifyPin() async {
    final notifier = ref.read(appLockProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final res = await notifier.verifyPin(_pin);

    if (res.isOk && mounted) {
      _navigateAfterUnlock();
    } else if (mounted) {
      setState(() {
        _pin = '';
        final failure = res.failureOrNull;
        if (failure is LockoutFailure) {
          final s = failure.remainingSeconds;
          _errorMessage = l10n?.ac10LockedOut(s) ??
              'Too many failed attempts. Try again in ${s}s';
          _startCountdownTimerIfNeeded();
        } else if (failure is InvalidPinFailure) {
          final count = failure.attemptsRemaining;
          final wrong = l10n?.ac10WrongPin ?? 'Incorrect PIN';
          final attempts = l10n?.ac10RemainingAttempts(count) ??
              '$count attempts remaining';
          _errorMessage = '$wrong. $attempts';
        } else {
          _errorMessage = l10n?.ac10WrongPin ?? 'Incorrect PIN';
        }
      });
    }
  }

  void _navigateAfterUnlock() {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    if (from != null && from.isNotEmpty) {
      context.go(from);
    } else if (context.canPop()) {
      context.pop(true);
    } else {
      context.go('/storage');
    }
  }

  void _showForgotPinDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          l10n?.ac10ForgotPinDialogTitle ?? 'Reset PIN by signing out?',
          style: AppTypography.h4.copyWith(fontWeight: FontWeight.bold),
        ),
        content: Text(
          l10n?.ac10ForgotPinDialogBody ??
              'For your security, resetting your PIN requires signing in '
                  'again. Your saved offline claims and photos on this device '
                  'will be preserved.',
          style: AppTypography.bodySmall,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              MaterialLocalizations.of(context).cancelButtonLabel,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final notifier = ref.read(appLockProvider.notifier);
              await notifier.forgotPin();
              if (mounted) {
                context.go('/auth');
              }
            },
            child: Text(
              l10n?.ac10ForgotPinSignOut ?? 'Sign out and reset',
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clock = ref.watch(clockProvider);
    final lockState = ref.watch(appLockProvider);
    final isLockedOut = lockState.isLockedOut(clock.now());
    final remainingSec = lockState.lockoutRemainingSeconds(clock.now());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.ink),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.sm),

                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: isLockedOut
                              ? AppColors.error.withOpacity(0.08)
                              : AppColors.primary.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isLockedOut ? Icons.lock_clock : Icons.lock_outline,
                          size: 28,
                          color: isLockedOut
                              ? AppColors.error
                              : AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n?.ac10Title ?? 'Enter Storage PIN',
                        style: AppTypography.h3.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n?.ac10Subtitle ?? 'Unlock My Storage to continue',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (index) {
                          final isFilled = index < _pin.length;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isFilled
                                  ? AppColors.primary
                                  : Colors.transparent,
                              border: Border.all(
                                color: isFilled
                                    ? AppColors.primary
                                    : const Color(0xFFCBD5E1),
                                width: 2,
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: AppSpacing.sm),
                      if (isLockedOut)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            l10n?.ac10LockedOut(remainingSec) ??
                                'Too many failed attempts. Try again in '
                                '${remainingSec}s',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                      const Spacer(),

                      _buildKeypad(lockState, isLockedOut),
                      const SizedBox(height: AppSpacing.sm),

                      TextButton(
                        onPressed: _showForgotPinDialog,
                        child: Text(
                          l10n?.ac10ForgotPin ?? 'Forgot PIN?',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildKeypad(AppLockState lockState, bool isLockedOut) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _keyButton('1', isLockedOut),
              _keyButton('2', isLockedOut),
              _keyButton('3', isLockedOut),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _keyButton('4', isLockedOut),
              _keyButton('5', isLockedOut),
              _keyButton('6', isLockedOut),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _keyButton('7', isLockedOut),
              _keyButton('8', isLockedOut),
              _keyButton('9', isLockedOut),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (lockState.canUseBiometrics && lockState.biometricsEnabled)
                _actionButton(
                  icon: Icons.fingerprint,
                  onTap: _tryBiometrics,
                )
              else
                const SizedBox(width: 72, height: 72),
              _keyButton('0', isLockedOut),
              _actionButton(
                icon: Icons.backspace_outlined,
                onTap: _onDeletePressed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _keyButton(String text, bool disabled) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Material(
        color: disabled ? const Color(0xFFF8FAFC) : const Color(0xFFF1F5F9),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: disabled ? null : () => _onDigitPressed(text),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: disabled ? const Color(0xFFCBD5E1) : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Center(
            child: Icon(
              icon,
              size: 28,
              color: AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
