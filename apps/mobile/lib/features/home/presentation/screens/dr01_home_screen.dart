import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/core/widgets/pp08_offline_sheet.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/notifications/application/notifications_providers.dart';
import 'package:mobile/features/tow_request/presentation/widgets/pp16_tow_contacting_sheet.dart';

class Dr01HomeScreen extends ConsumerWidget {
  const Dr01HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isOffline = ref.watch(isOfflineProvider);
    final summaryAsync = ref.watch(homeSummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (isOffline) const OfflineBanner(),
            Expanded(
              child: summaryAsync.when(
                loading: () => const _Dr01SkeletonView(),
                error: (error, _) => Center(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: ErrorView(
                      message: error.toString(),
                      onRetry: () => ref.refresh(homeSummaryProvider),
                    ),
                  ),
                ),
                data: (summary) => RefreshIndicator(
                  onRefresh: () => ref.refresh(homeSummaryProvider.future),
                  child: _Dr01ContentView(
                    summary: summary,
                    isOffline: isOffline,
                    l10n: l10n,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeNotificationBell extends ConsumerWidget {
  const _HomeNotificationBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final badgeText = unreadCount > 99 ? '99+' : '$unreadCount';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          key: const ValueKey('dr01_notif_bell'),
          onPressed: () => context.push('/notifications'),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: AppColors.ink,
              size: 22,
            ),
          ),
        ),
        if (unreadCount > 0)
          PositionedDirectional(
            top: 4,
            end: 4,
            child: Container(
              key: const ValueKey('dr01_notif_badge'),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Dr01ContentView extends StatelessWidget {
  const _Dr01ContentView({
    required this.summary,
    required this.isOffline,
    required this.l10n,
  });

  final HomeSummary summary;
  final bool isOffline;
  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      children: [

        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFF0F2B48),
                shape: BoxShape.circle,
              ),
              child: Text(
                summary.userName.isNotEmpty
                    ? summary.userName.substring(0, 1).toUpperCase()
                    : 'A',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n?.dr01Greeting ?? 'Good morning',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    summary.userName,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
            const _HomeNotificationBell(),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        InkWell(
          onTap: () => context.push('/claims/new'),
          borderRadius: AppRadius.sheet,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: const BoxDecoration(
              color: Color(0xFF0F2B48),
              borderRadius: AppRadius.sheet,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.dr01HeroTitle ?? 'I had an accident',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n?.dr01HeroSubtitle ??
                            'Get help, take photos, start your claim.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.camera_alt_outlined,
                iconBg: const Color(0xFFEFF6FF),
                iconColor: const Color(0xFF2563EB),
                title: l10n?.dr01QuickSceneTitle ?? 'Scene photos',
                subtitle: l10n?.dr01QuickSceneSubtitle ?? 'No typing',
                onTap: () => context.push('/camera?type=scene&scene=1'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.local_shipping_outlined,
                iconBg: const Color(0xFFFEF3C7),
                iconColor: const Color(0xFFD97706),
                title: l10n?.dr01QuickTowTitle ?? 'Tow truck',
                subtitle: l10n?.dr01QuickTowSubtitle ?? 'Find operators',
                onTap: () {
                  if (isOffline) {
                    Pp08OfflineSheet.show(context);
                  } else {
                    Pp16TowContactingSheet.show(context);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        if (summary.localDraft != null || summary.draftClaim != null) ...[
          Text(
            l10n?.dr01ContinueClaimHeader ?? 'Continue your claim',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          () {
            final local = summary.localDraft;
            final draftId = local?.id ?? summary.draftClaim!.id;
            final step = local?.currentStep ?? 4;
            final totalSteps = local?.totalSteps ?? 11;
            final daysLeft = local != null ? local.daysLeft : 5;
            final isExpired = daysLeft != null && daysLeft < 0;
            final savedHm = local != null
                ? '${local.savedAt.hour.toString().padLeft(2, '0')}:'
                    '${local.savedAt.minute.toString().padLeft(2, '0')}'
                : '14:32';
            final title = local?.vehicleLabel ??
                summary.draftClaim?.vehicleLabel ??
                l10n?.dr01DraftTitle ??
                'Collision with a vehicle';

            return Container(
              key: const ValueKey('dr01_resume_draft_card'),
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.card,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (daysLeft != null)
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isExpired
                                  ? AppColors.errorBg
                                  : const Color(0xFFFEF3C7),
                              borderRadius: AppRadius.badge,
                            ),
                            child: Text(
                              isExpired
                                  ? (l10n?.pp01DeadlineExpired(
                                        daysLeft.abs(),
                                      ) ??
                                      '${daysLeft.abs()}d overdue')
                                  : (l10n?.dr01DaysLeftToDeclare(daysLeft) ??
                                      '$daysLeft days left to declare'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isExpired
                                    ? AppColors.error
                                    : const Color(0xFFB45309),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      const SizedBox(width: 8),
                      Text(
                        l10n?.dr01StepOf(step, totalSteps) ??
                            'Step $step of $totalSteps',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n?.dr01SavedAt(savedHm) ??
                        'Saved on this device at $savedHm',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: step / totalSteps,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppColors.blue),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: l10n?.dr01ContinueClaimButton ?? 'Continue claim',
                    onPressed: () => context.push('/claims/draft/$draftId'),
                  ),
                ],
              ),
            );
          }(),
          const SizedBox(height: AppSpacing.md),
        ],

        if (summary.activeClaim != null)
          InkWell(
            onTap: () => context.push('/claims'),
            borderRadius: AppRadius.card,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.card,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF),
                      borderRadius: AppRadius.card,
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: Color(0xFF2563EB),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary.activeClaim!.claimNumber,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          summary.activeClaim!.vehicleLabel,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        StatusChip(
                          label: summary.activeClaim!.status.name,
                          type: switch (summary.activeClaim!.status) {
                            ClaimStatus.approved => StatusChipType.success,
                            ClaimStatus.rejected => StatusChipType.error,
                            ClaimStatus.requiresInfo =>
                              StatusChipType.warning,
                            _ => StatusChipType.info,
                          },
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.assignment_turned_in_outlined,
                  color: AppColors.textSecondary,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l10n?.dr01NoActiveClaimTitle ?? 'No active claims',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.md),

        if (summary.primaryVehicle != null)
          InkWell(
            onTap: () => context.push('/settings/vehicles'),
            borderRadius: AppRadius.card,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.card,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${summary.primaryVehicle!.make} '
                          '${summary.primaryVehicle!.model}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n?.dr01PolicyVerified ?? 'Policy verified',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  PlateBadge(
                    plateNumber: summary.primaryVehicle!.plate,
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF16A34A),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n?.dr01NoVehicleTitle ?? 'No vehicle registered',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: () => context.push('/settings/vehicles'),
                  child: Text(l10n?.dr03Title ?? 'My vehicles'),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.md),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 4,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${summary.subscriptionPlan} · until '
                  '${summary.subscriptionValidUntil}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusChip(
                label: l10n?.dr01SubscriptionActive ?? 'Active',
                type: StatusChipType.success,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                borderRadius: AppRadius.card,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dr01SkeletonView extends StatelessWidget {
  const _Dr01SkeletonView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      children: const [
        Row(
          children: [
            SkeletonCircle(radius: 24),
            SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLine(width: 80, height: 12),
                SizedBox(height: 6),
                SkeletonLine(width: 120, height: 18),
              ],
            ),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        SkeletonBox(width: double.infinity, height: 120),
        SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: SkeletonBox(width: double.infinity, height: 72)),
            SizedBox(width: AppSpacing.md),
            Expanded(child: SkeletonBox(width: double.infinity, height: 72)),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        SkeletonBox(width: double.infinity, height: 160),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(width: double.infinity, height: 72),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(width: double.infinity, height: 60),
      ],
    );
  }
}
