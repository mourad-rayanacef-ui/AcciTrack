import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/application/staff_providers.dart';

class Pp19TakeCaseDialog extends ConsumerStatefulWidget {
  const Pp19TakeCaseDialog({
    required this.claim,
    super.key,
  });

  final ClaimSummary claim;

  static Future<bool> show(BuildContext context, ClaimSummary claim) async {
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Pp19TakeCaseDialog(claim: claim),
    );
    return res ?? false;
  }

  @override
  ConsumerState<Pp19TakeCaseDialog> createState() => _Pp19TakeCaseDialogState();
}

class _Pp19TakeCaseDialogState extends ConsumerState<Pp19TakeCaseDialog> {
  bool _isSubmitting = false;
  String? _errorText;

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });
    final res = await ref
        .read(staffDecisionControllerProvider)
        .assignClaim(widget.claim.id);
    if (!mounted) return;
    switch (res) {
      case Ok():
        Navigator.of(context).pop(true);
      case Err(:final failure):
        setState(() {
          _isSubmitting = false;
          _errorText = _failureText(failure, AppLocalizations.of(context));
        });
    }
  }

  String _failureText(Failure failure, AppLocalizations? l10n) {
    return switch (failure.code) {
      'conflict' => l10n?.errorConflict ?? 'This claim was already taken.',
      'permission_denied' =>
        l10n?.errorPermissionDenied ?? 'Permission denied.',
      'network' => l10n?.errorNetwork ?? 'Network unavailable.',
      _ => l10n?.errorUnknown ?? 'Could not assign claim.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.borderXl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.blueLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.description_outlined,
                color: AppColors.blue,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.pp19Title ?? 'Take this case?',
              style: AppTypography.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n?.pp19Body(
                    widget.claim.claimNumber,
                    widget.claim.driverName,
                  ) ??
                  '${widget.claim.claimNumber} · ${widget.claim.driverName} '
                  'will be assigned to you, and the driver will see you as '
                  'the adjuster.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (_errorText != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _errorText!,
                style: AppTypography.caption.copyWith(color: AppColors.error),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n?.pp19Confirm ?? 'Take this case',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n?.pp19Cancel ?? 'Cancel',
              variant: AppButtonVariant.outlined,
              onPressed: _isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
