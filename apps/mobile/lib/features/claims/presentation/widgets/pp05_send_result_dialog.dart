import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/claims/application/claim_submission_facade.dart';
import 'package:mobile/features/claims/application/submission_progress_provider.dart';

class Pp05SendResultDialog extends ConsumerWidget {
  const Pp05SendResultDialog({
    required this.claimNumber,
    this.draftId,
    this.isQueuedOffline = false,
    super.key,
  });

  final String claimNumber;
  final String? draftId;
  final bool isQueuedOffline;

  static Future<void> show(
    BuildContext context, {
    required String claimNumber,
    String? draftId,
    bool isQueuedOffline = false,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Pp05SendResultDialog(
        claimNumber: claimNumber,
        draftId: draftId,
        isQueuedOffline: isQueuedOffline,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progressAsync = draftId != null
        ? ref.watch(submissionProgressProvider(draftId!))
        : null;
    final progress = progressAsync?.valueOrNull;

    final effectiveStatus = progress?.status ??
        (isQueuedOffline
            ? SubmissionStatus.queuedOffline
            : SubmissionStatus.sent);
    final resolvedNumber = progress?.claimNumber ?? claimNumber;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: _buildBody(
          context: context,
          ref: ref,
          l10n: l10n,
          status: effectiveStatus,
          claimNumber: resolvedNumber,
          progress: progress,
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required WidgetRef ref,
    required AppLocalizations? l10n,
    required SubmissionStatus status,
    required String claimNumber,
    required SubmissionProgress? progress,
  }) {
    switch (status) {
      case SubmissionStatus.sending:
        final uploaded = progress?.uploadedCount ?? 0;
        final total = progress?.totalUploads ?? 0;
        final label = total > 0 && uploaded < total
            ? (l10n?.pp05UploadProgress(uploaded, total) ??
                '$uploaded of $total photos uploaded')
            : (l10n?.pp05SendingForm ??
                'Registering claim with your insurer...');
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_upload_outlined,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.pp05SendingTitle ?? 'Sending your claim...',
              style: AppTypography.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            LinearProgressIndicator(
              value: progress?.fraction ?? 0.1,
              backgroundColor: AppColors.border,
              color: AppColors.primary,
              borderRadius: AppRadius.borderFull,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              key: const ValueKey('pp05_progress_text'),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n?.pp05ViewClaims ?? 'View My Claims',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );

      case SubmissionStatus.queuedOffline:
        final uploaded = progress?.uploadedCount ?? 0;
        final total = progress?.totalUploads ?? 0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.warningSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.schedule,
                color: AppColors.warningDark,
                size: 36,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.pp05QueuedTitle ?? 'Claim queued offline',
              style: AppTypography.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n?.pp05QueuedOfflineSubtitle ??
                  l10n?.pp05QueuedBody ??
                  'You are offline. Your claim and photos are saved safely '
                      'and will upload automatically when you reconnect.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (total > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n?.pp05UploadProgress(uploaded, total) ??
                    '$uploaded of $total photos uploaded',
                key: const ValueKey('pp05_progress_text'),
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n?.pp05ViewClaims ?? 'View My Claims',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );

      case SubmissionStatus.entitlementBlocked:
      case SubmissionStatus.failed:
        final isEntitlement = status == SubmissionStatus.entitlementBlocked;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.errorBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: 36,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              isEntitlement
                  ? (l10n?.pp05EntitlementBlockedTitle ??
                      'Subscription required to submit')
                  : (l10n?.pp05SendFailedTitle ?? 'Could not send claim'),
              style: AppTypography.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isEntitlement
                  ? (l10n?.pp05EntitlementBlockedBody ??
                      'Your draft and photos remain safely saved in the '
                          'queue. Once your plan is active, tap Retry to send.')
                  : (progress?.lastError ?? 'Submission failed. Tap Retry.'),
              key: const ValueKey('pp05_error_body'),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n?.pp05CloseButton ?? 'Close',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                if (draftId != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: l10n?.pp05RetryButton ?? 'Retry',
                      onPressed: () => unawaited(
                        ref
                            .read(claimSubmissionFacadeProvider)
                            .retrySubmission(draftId!),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        );

      case SubmissionStatus.sent:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.successSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: AppColors.success,
                size: 36,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.pp05SentTitle ?? 'Claim submitted!',
              style: AppTypography.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n?.pp05SentBody(claimNumber) ??
                  'Your claim has been submitted. Reference: $claimNumber',
              key: const ValueKey('pp05_sent_body'),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n?.pp05ViewClaims ?? 'View My Claims',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
    }
  }
}
