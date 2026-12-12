import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/security/domain/services/flag_secure_service.dart';
import 'package:mobile/features/subscription/application/subscription_providers.dart';
import 'package:mobile/features/subscription/domain/entities/subscription_info.dart';

class Ac12SubscriptionScreen extends ConsumerWidget {
  const Ac12SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sub = ref.watch(subscriptionProvider);

    final (statusLabel, chipType) = switch (sub.status) {
      SubscriptionStatus.none => (
          l10n?.ac12StatusNone ?? 'No active subscription',
          StatusChipType.neutral,
        ),
      SubscriptionStatus.active => (
          l10n?.ac12StatusActive ?? 'Active',
          StatusChipType.success,
        ),
      SubscriptionStatus.grace => (
          l10n?.ac12StatusGrace ?? 'Grace period',
          StatusChipType.warning,
        ),
      SubscriptionStatus.expired => (
          l10n?.ac12StatusExpired ?? 'Expired',
          StatusChipType.error,
        ),
      SubscriptionStatus.suspended => (
          l10n?.ac12StatusSuspended ?? 'Suspended',
          StatusChipType.error,
        ),
    };

    final renewalStr = sub.validUntil != null
        ? sub.validUntil!.toIso8601String().substring(0, 10)
        : (l10n?.ac12NoRenewal ?? 'No renewal date');

    return FlagSecureScope(
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n?.ac12Title ?? 'My subscription'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            sub.planName,
                            style: AppTypography.h4.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        StatusChip(label: statusLabel, type: chipType),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      sub.companyName,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      sub.validUntil != null
                          ? (l10n?.ac12RenewalDate(renewalStr) ??
                              'Renews on: $renewalStr')
                          : renewalStr,
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: sub.status == SubscriptionStatus.active
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHover,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.borderStrong.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n?.ac12ManagedNotice ??
                            'Your subscription is managed directly by your '
                            'fleet manager or insurance company. No payments '
                            'are processed in the app.',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Text(
                l10n?.ac12FeaturesTitle ?? 'Included benefits',
                style: AppTypography.label.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              ..._buildFeaturesList(l10n, sub),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFeaturesList(
    AppLocalizations? l10n,
    SubscriptionInfo sub,
  ) {
    final benefits = [
      (
        'claims',
        l10n?.ac12Feature1 ?? 'Unlimited accident declarations',
      ),
      (
        'scene_capture',
        l10n?.ac12Feature2 ??
            'Cryptographic photo watermarking & tamper check',
      ),
      (
        'chat',
        l10n?.ac12Feature3 ?? 'Direct adjuster messaging',
      ),
      (
        'tow',
        l10n?.ac12Feature4 ?? 'Assistance & roadside towing coordination',
      ),
    ];

    return benefits.map((item) {
      final isIncluded = sub.hasFeature(item.$1);
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(
          children: [
            Icon(
              isIncluded ? Icons.check_circle : Icons.remove_circle_outline,
              color: isIncluded ? AppColors.success : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                item.$2,
                style: AppTypography.bodySmall.copyWith(
                  color: isIncluded ? AppColors.ink : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
