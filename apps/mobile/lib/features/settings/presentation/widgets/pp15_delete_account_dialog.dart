import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';

class Pp15DeleteAccountDialog extends StatefulWidget {
  const Pp15DeleteAccountDialog({super.key});

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const Pp15DeleteAccountDialog(),
    );
  }

  @override
  State<Pp15DeleteAccountDialog> createState() =>
      _Pp15DeleteAccountDialogState();
}

class _Pp15DeleteAccountDialogState extends State<Pp15DeleteAccountDialog> {
  final _controller = TextEditingController();
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = _controller.text.trim().toUpperCase();
    final valid = text == 'DELETE' || text == 'SUPPRIMER' || text == 'حذف';
    if (valid != _isValid) {
      setState(() => _isValid = valid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final requiredKeyword = switch (locale) {
      'fr' => 'SUPPRIMER',
      'ar' => 'حذف',
      _ => 'DELETE',
    };

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_forever_outlined,
                    color: AppColors.error,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n?.pp15Title ?? 'Delete account?',
                style: AppTypography.h4.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n?.pp15Body ??
                    'This action will soft-delete your account for 30 days. '
                    'All claims that must legally be kept are anonymised. '
                    'Type $requiredKeyword below to confirm.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _controller,
                hint: 'Type $requiredKeyword',
                label: 'Confirmation',
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: l10n?.pp15Confirm ?? 'Delete my account',
                onPressed: _isValid
                    ? () => Navigator.of(context).pop(_controller.text.trim())
                    : null,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: l10n?.pp15Cancel ?? 'Cancel',
                variant: AppButtonVariant.outlined,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
