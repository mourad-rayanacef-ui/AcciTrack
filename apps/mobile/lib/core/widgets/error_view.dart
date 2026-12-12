import 'package:flutter/material.dart';
import 'package:mobile/core/error/error_mapper.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    this.error,
    this.message,
    this.onRetry,
  });

  final Object? error;
  final String? message;
  final VoidCallback? onRetry;

  String _resolveMessage(BuildContext context) {
    if (message != null) return message!;
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return 'An error occurred';

    final failure = error is Failure
        ? error! as Failure
        : ErrorMapper.fromException(error ?? 'unknown');

    return switch (failure.code) {
      'network' => l10n.errorNetwork,
      'timeout' => l10n.errorTimeout,
      'unauthenticated' => l10n.errorUnauthenticated,
      'permission_denied' => l10n.errorPermissionDenied,
      'not_found' => l10n.errorNotFound,
      'conflict' => l10n.errorConflict,
      'rate_limited' => l10n.errorRateLimited,
      'entitlement_required' => l10n.errorEntitlementRequired,
      'validation' => l10n.errorValidation,
      'schema_outdated' => l10n.errorSchemaOutdated,
      'evidence_hash_mismatch' => l10n.errorEvidenceHashMismatch,
      'evidence_too_large' => l10n.errorEvidenceTooLarge,
      'location_unavailable' => l10n.errorLocationUnavailable,
      'claim_closed' => l10n.errorClaimClosed,
      'illegal_transition' => l10n.errorIllegalTransition,
      'tenant_mismatch' => l10n.errorTenantMismatch,
      'offer_taken' => l10n.errorOfferTaken,
      'offer_expired' => l10n.errorOfferExpired,
      'maintenance' => l10n.errorMaintenance,
      'update_required' => l10n.errorUpdateRequired,
      'app_check_failed' => l10n.errorAppCheckFailed,
      _ => l10n.errorUnknown,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final errorMsg = _resolveMessage(context);

    return Padding(
      padding: AppSpacing.screenPadding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.errorBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: 36,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n?.errorStateDefaultTitle ?? 'Error',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              errorMsg,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: 160,
                child: AppButton(
                  label: l10n?.commonRetry ?? 'Retry',
                  onPressed: onRetry,
                  icon: Icons.refresh,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
