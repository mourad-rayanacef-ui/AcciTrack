import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/features/security/application/app_lock_providers.dart';
import 'package:mobile/features/security/domain/services/pin_validator.dart';

class Ac09LockSetupScreen extends ConsumerStatefulWidget {
  const Ac09LockSetupScreen({super.key});

  @override
  ConsumerState<Ac09LockSetupScreen> createState() =>
      _Ac09LockSetupScreenState();
}

class _Ac09LockSetupScreenState extends ConsumerState<Ac09LockSetupScreen> {
  String _pin = '';
  String _confirmedPin = '';
  bool _isConfirming = false;
  bool _enableBiometrics = true;
  String? _errorMessage;

  void _onDigitPressed(String digit) {
    if (_isConfirming) {
      if (_confirmedPin.length >= 4) return;
      setState(() {
        _errorMessage = null;
        _confirmedPin += digit;
      });
      if (_confirmedPin.length == 4) {
        _handleConfirmation();
      }
    } else {
      if (_pin.length >= 4) return;
      setState(() {
        _errorMessage = null;
        _pin += digit;
      });
      if (_pin.length == 4) {
        _handleFirstEntry();
      }
    }
  }

  void _onDeletePressed() {
    setState(() {
      _errorMessage = null;
      if (_isConfirming) {
        if (_confirmedPin.isNotEmpty) {
          _confirmedPin =
              _confirmedPin.substring(0, _confirmedPin.length - 1);
        }
      } else {
        if (_pin.isNotEmpty) {
          _pin = _pin.substring(0, _pin.length - 1);
        }
      }
    });
  }

  void _handleFirstEntry() {
    final validationError = PinValidator.validate(_pin);
    if (validationError != null) {
      final l10n = AppLocalizations.of(context);
      setState(() {
        _errorMessage = validationError == 'trivial_pin'
            ? (l10n?.ac09TrivialPinError ??
                'Choose a less predictable PIN (avoid 1234, 0000, etc.)')
            : 'PIN must be exactly 4 digits';
        _pin = '';
      });
      return;
    }

    setState(() {
      _isConfirming = true;
      _errorMessage = null;
    });
  }

  Future<void> _handleConfirmation() async {
    final l10n = AppLocalizations.of(context);
    if (_confirmedPin != _pin) {
      setState(() {
        _errorMessage = l10n?.ac09MismatchError ??
            'PINs do not match. Please try again.';
        _confirmedPin = '';
      });
      return;
    }

    final notifier = ref.read(appLockProvider.notifier);
    final res = await notifier.setupPin(
      _pin,
      enableBiometrics: _enableBiometrics,
    );

    if (res.isOk && mounted) {
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lockState = ref.watch(appLockProvider);
    final currentCode = _isConfirming ? _confirmedPin : _pin;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(l10n?.ac09Title ?? 'Set up Storage PIN'),
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop(false);
              } else {
                context.go('/home');
              }
            },
            child: Text(
              l10n?.ac09Skip ?? 'Skip',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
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
                      const SizedBox(height: AppSpacing.md),

                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_outline,
                          size: 28,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      Text(
                        _isConfirming
                            ? (l10n?.ac09ConfirmSubtitle ??
                                'Confirm your 4-digit PIN')
                            : (l10n?.ac09Subtitle ??
                                'Choose a 4-digit PIN to secure '
                                    'your claims and photos'),
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (index) {
                          final isFilled = index < currentCode.length;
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
                      if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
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

                      if (!_isConfirming && lockState.canUseBiometrics) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n?.ac09EnableBiometrics ??
                                    'Enable biometric unlock',
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              Switch.adaptive(
                                value: _enableBiometrics,
                                onChanged: (val) {
                                  setState(() => _enableBiometrics = val);
                                },
                                activeColor: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],

                      const Spacer(),

                      _buildKeypad(),
                      const SizedBox(height: AppSpacing.sm),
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

  Widget _buildKeypad() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _keyButton('1'),
              _keyButton('2'),
              _keyButton('3'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _keyButton('4'),
              _keyButton('5'),
              _keyButton('6'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _keyButton('7'),
              _keyButton('8'),
              _keyButton('9'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 72, height: 72),
              _keyButton('0'),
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

  Widget _keyButton(String text) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Material(
        color: const Color(0xFFF1F5F9),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _onDigitPressed(text),
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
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
              size: 26,
              color: AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
