import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/async_value_view.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/vehicles/application/vehicles_providers.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

class Dr03VehiclesScreen extends ConsumerWidget {
  const Dr03VehiclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isOffline = ref.watch(isOfflineProvider);
    final vehiclesAsync = ref.watch(vehiclesControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (isOffline) const OfflineBanner(),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [

                  InkWell(
                    onTap: () => context.pop(),
                    borderRadius: AppRadius.card,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.card,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.ink,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.dr03Title ?? 'My vehicles',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n?.dr03Subtitle ?? 'Used to check your photos',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: AsyncValueView<List<Vehicle>>(
                value: vehiclesAsync,
                loading: () => const _Dr03SkeletonList(),
                onRetry: () =>
                    ref.read(vehiclesControllerProvider.notifier).refresh(),
                data: (vehicles) {
                  if (vehicles.isEmpty) {
                    return Center(
                      child: EmptyState(
                        icon: Icons.directions_car_outlined,
                        title: l10n?.dr03EmptyTitle ?? 'No vehicles yet',
                        subtitle:
                            'Your insurer or company registers insured '
                            'vehicles to your account.',
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    itemCount: vehicles.length + 1,
                    itemBuilder: (context, index) {
                      if (index == vehicles.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.lg,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  l10n?.dr03FooterNotice ??
                                      'These details are used only to compare'
                                      ' your claim photos with your plate.'
                                      ' Your insurer verifies the policy.',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final vehicle = vehicles[index];
                      return _VehicleCard(
                        vehicle: vehicle,
                        l10n: l10n,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.l10n,
  });

  final Vehicle vehicle;
  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final remainingDays = vehicle.policyExpiry.difference(now).inDays;
    final remainingMonths = (remainingDays / 30).ceil();

    final isExpired = remainingDays <= 0;
    final expiryText = isExpired
        ? (l10n?.dr03Expired ?? 'Expired')
        : remainingDays <= 45
            ? (l10n?.dr03ExpiresInDays(remainingDays) ??
                'Expires in $remainingDays days')
            : (l10n?.dr03ExpiresInMonths(remainingMonths) ??
                'Expires in $remainingMonths months');

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${vehicle.make} ${vehicle.model}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${vehicle.year}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (vehicle.isPrimary)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF),
                      borderRadius: AppRadius.badge,
                    ),
                    child: Text(
                      l10n?.dr03Primary ?? 'Primary',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blue,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            PlateBadge(plateNumber: vehicle.plate),
            const SizedBox(height: AppSpacing.md),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n?.dr03Insurer ?? 'Insurer',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  vehicle.insurerName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n?.dr03Policy ?? 'Policy',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  vehicle.policyNumber,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                StatusChip(
                  label: vehicle.verificationStatus ==
                          VehicleVerificationStatus.verified
                      ? (l10n?.dr03PolicyVerified ?? 'Policy verified')
                      : (l10n?.dr03ToBeVerified ?? 'To be verified'),
                  type: vehicle.verificationStatus ==
                          VehicleVerificationStatus.verified
                      ? StatusChipType.success
                      : StatusChipType.warning,
                ),
                StatusChip(
                  label: expiryText,
                  type: isExpired
                      ? StatusChipType.error
                      : remainingDays <= 45
                          ? StatusChipType.warning
                          : StatusChipType.neutral,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dr03SkeletonList extends StatelessWidget {
  const _Dr03SkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      itemCount: 2,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 140, height: 20),
              SizedBox(height: 6),
              SkeletonBox(width: 60, height: 14),
              SizedBox(height: AppSpacing.md),
              SkeletonBox(width: 180, height: 38),
              SizedBox(height: AppSpacing.md),
              SkeletonLine(),
              SizedBox(height: AppSpacing.xs),
              SkeletonLine(),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  SkeletonBox(width: 100, height: 26),
                  SizedBox(width: 8),
                  SkeletonBox(width: 110, height: 26),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
