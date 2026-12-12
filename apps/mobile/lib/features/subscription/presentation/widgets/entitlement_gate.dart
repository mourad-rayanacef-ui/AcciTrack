import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/subscription/application/subscription_providers.dart';
import 'package:mobile/features/subscription/presentation/widgets/pp07_need_subscription_sheet.dart';

class EntitlementGate extends ConsumerWidget {
  const EntitlementGate({
    required this.feature,
    required this.child,
    super.key,
    this.lockedPlaceholder,
    this.showSoftBanner = true,
  });

  final String feature;
  final Widget child;
  final Widget? lockedPlaceholder;
  final bool showSoftBanner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEntitled = ref.watch(featureEntitlementProvider(feature));
    final remoteConfig = ref.watch(remoteConfigProvider);
    final enforcement = remoteConfig.subscriptionEnforcement;
    final sub = ref.watch(subscriptionProvider);
    final l10n = AppLocalizations.of(context);

    if (isEntitled) {
      if (enforcement == 'soft' && !sub.isActiveOrGrace && showSoftBanner) {
        return Column(
          children: [
            _buildSoftBanner(context, l10n),
            Expanded(child: child),
          ],
        );
      }
      return child;
    }

    return lockedPlaceholder ?? _buildLockedPlaceholder(context, l10n);
  }

  Widget _buildSoftBanner(BuildContext context, AppLocalizations? l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      color: AppColors.warningSurface,
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            size: 16,
            color: AppColors.warningDark,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              l10n?.ac12SoftWarning ??
                  'Subscription inactive. Running in grace mode.',
              style: AppTypography.caption.copyWith(
                color: AppColors.warningDark,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () => context.push('/settings/subscription'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              l10n?.pp07ContactManager ?? 'View',
              style: AppTypography.caption.copyWith(
                color: AppColors.warningDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockedPlaceholder(BuildContext context, AppLocalizations? l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.warningSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outline,
                size: 32,
                color: AppColors.warningDark,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.pp07Title ?? 'Subscription required',
              style: AppTypography.h3.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n?.pp07Body ??
                  'An active subscription or employer entitlement is required '
                      'to declare new claims. Please contact your fleet '
                      'manager or insurer.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: l10n?.pp07ContactManager ?? 'View subscription',
              onPressed: () {
                Pp07NeedSubscriptionSheet.show(context).then((viewSub) {
                  if ((viewSub ?? false) && context.mounted) {
                    context.push('/settings/subscription');
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
