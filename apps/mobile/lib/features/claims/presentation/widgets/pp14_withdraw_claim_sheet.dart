import 'package:flutter/material.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';

class Pp14WithdrawClaimSheet extends StatefulWidget {
  const Pp14WithdrawClaimSheet({super.key, this.onConfirm});

  final Future<Result<void>> Function(String reason)? onConfirm;

  static Future<String?> show(
    BuildContext context, {
    Future<Result<void>> Function(String reason)? onConfirm,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Pp14WithdrawClaimSheet(onConfirm: onConfirm),
    );
  }

  @override
  State<Pp14WithdrawClaimSheet> createState() => _Pp14WithdrawClaimSheetState();
}

class _Pp14WithdrawClaimSheetState extends State<Pp14WithdrawClaimSheet> {
  final _reasonController = TextEditingController();
  String? _selectedKey;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  List<({String key, String label})> _options(AppLocalizations? l10n) => [
        (
          key: 'mistake',
          label: l10n?.pp14ReasonMistake ?? 'I made a mistake',
        ),
        (
          key: 'settled',
          label: l10n?.pp14ReasonSettled ??
              'Settled directly with the other driver',
        ),
        (
          key: 'no_longer',
          label: l10n?.pp14ReasonNoLonger ?? 'I no longer want to claim',
        ),
        (
          key: 'other',
          label: l10n?.pp14ReasonOther ?? 'Other',
        ),
      ];

  String _resolvedReason(AppLocalizations? l10n) {
    final options = _options(l10n);
    if (_selectedKey == 'other') {
      final typed = _reasonController.text.trim();
      if (typed.isNotEmpty) return typed;
    }
    if (_selectedKey != null) {
      for (final opt in options) {
        if (opt.key == _selectedKey) return opt.label;
      }
    }
    return _reasonController.text.trim();
  }

  String _mapError(Failure failure, AppLocalizations? l10n) {
    if (failure is NetworkFailure) {
      return l10n?.pp14ErrorFailed ??
          'Could not withdraw claim. Please check your connection.';
    }
    return l10n?.pp14ErrorFailed ??
        'Could not withdraw claim. Please check your connection.';
  }

  Future<void> _submit(AppLocalizations? l10n) async {
    final reason = _resolvedReason(l10n);
    final callback = widget.onConfirm;
    if (callback == null) {
      Navigator.of(context).pop(reason);
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    final result = await callback(reason);
    if (!mounted) return;

    switch (result) {
      case Ok<void>():
        Navigator.of(context).pop(reason);
      case Err<void>(:final failure):
        setState(() {
          _submitting = false;
          _errorMessage = _mapError(failure, l10n);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final options = _options(l10n);

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: AppSpacing.lg + bottomInset,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.errorBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.error,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n?.pp14Title ?? 'Withdraw claim',
                      style: AppTypography.h3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              for (final option in options) ...[
                _WithdrawReasonOption(
                  label: option.label,
                  selected: _selectedKey == option.key,
                  enabled: !_submitting,
                  onTap: () => setState(() => _selectedKey = option.key),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],

              if (_selectedKey == 'other') ...[
                const SizedBox(height: AppSpacing.xs),
                IgnorePointer(
                  ignoring: _submitting,
                  child: AppTextField(
                    controller: _reasonController,
                    label: l10n?.pp14ReasonLabel ??
                        'Reason for withdrawal (optional)',
                    hint: l10n?.pp14ReasonSettled ??
                        'Settled directly with the other driver',
                    maxLines: 2,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),

              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n?.pp14Warning ??
                            'A withdrawn claim cannot be reopened. You can '
                                'file a new one while the deadline is open.',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  key: const ValueKey('pp14_error_banner'),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.error),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.error,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),

              AppButton(
                label: l10n?.pp14Confirm ?? 'Withdraw claim',
                variant: AppButtonVariant.danger,
                isLoading: _submitting,
                onPressed: () => _submit(l10n),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: l10n?.pp14Cancel ?? 'Keep claim',
                variant: AppButtonVariant.outlined,
                onPressed:
                    _submitting ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WithdrawReasonOption extends StatelessWidget {
  const _WithdrawReasonOption({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.errorBg : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? AppColors.error : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 20,
                color: selected ? AppColors.error : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
