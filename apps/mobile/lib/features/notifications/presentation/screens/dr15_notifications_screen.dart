import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/notifications/push_gateway.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/notifications/application/notifications_providers.dart';
import 'package:mobile/features/notifications/domain/entities/app_notification.dart';

class Dr15NotificationsScreen extends ConsumerWidget {
  const Dr15NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifsAsync = ref.watch(notificationsProvider);
    final topPadding = MediaQuery.of(context).padding.top;
    final now = ref.read(clockProvider).now();

    ref.listen<AsyncValue<NotificationsState>>(notificationsProvider, (
      prev,
      next,
    ) {
      final failure = next.valueOrNull?.lastFailure;
      if (failure != null && failure != prev?.valueOrNull?.lastFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n?.dr15MarkReadFailed ??
                  'Could not update notification status',
            ),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              padding: EdgeInsetsDirectional.fromSTEB(
                16,
                topPadding + 12,
                16,
                12,
              ),
              color: AppColors.background,
              child: Row(
                children: [
                  Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const BackButtonIcon(),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      l10n?.dr15Title ?? 'Notifications',
                      style: AppTypography.h2.copyWith(color: AppColors.ink),
                    ),
                  ),
                  TextButton(
                    onPressed: () => unawaited(
                      ref.read(notificationsProvider.notifier).markAllAsRead(),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(l10n?.dr15MarkAllRead ?? 'Mark all read'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: notifsAsync.when(
                loading: _buildSkeletonList,
                error: (err, _) => ErrorView(
                  message:
                      l10n?.dr15LoadError ?? 'Failed to load notifications',
                  onRetry: () =>
                      ref.read(notificationsProvider.notifier).refresh(),
                ),
                data: (state) {
                  final items = state.items;
                  if (items.isEmpty) {
                    return Center(
                      child: EmptyState(
                        icon: Icons.notifications_none_outlined,
                        title: l10n?.dr15EmptyTitle ?? 'No notifications yet',
                        subtitle: l10n?.dr15EmptySubtitle ??
                            'Important claim updates and inspection alerts '
                                'will appear here.',
                      ),
                    );
                  }

                  final splitIndex = items.indexWhere(
                    (n) => now.difference(n.createdAt).inHours >= 24,
                  );
                  final totalCount =
                      items.length + (state.isLoadingMore ? 1 : 0);

                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.maxScrollExtent > 0 &&
                          notification.metrics.pixels >=
                              notification.metrics.maxScrollExtent * 0.8) {
                        unawaited(
                          ref.read(notificationsProvider.notifier).loadMore(),
                        );
                      }
                      return false;
                    },
                    child: RefreshIndicator(
                      onRefresh: () =>
                          ref.read(notificationsProvider.notifier).refresh(),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: totalCount,
                        addAutomaticKeepAlives: false,
                        itemBuilder: (context, index) {
                          if (index >= items.length) {
                            return const Padding(
                              padding: EdgeInsets.only(bottom: 12),
                              child: SkeletonBox(
                                width: double.infinity,
                                height: 72,
                              ),
                            );
                          }

                          final n = items[index];
                          final isToday =
                              now.difference(n.createdAt).inHours < 24;
                          final showTodayHeader = index == 0 && isToday;
                          final showEarlierHeader = index == splitIndex ||
                              (splitIndex == 0 && index == 0);

                          return Column(
                            key: ValueKey('notif_row_${n.id}'),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (showTodayHeader)
                                _SectionHeader(
                                  title: l10n?.dr15Today ?? 'TODAY',
                                ),
                              if (showEarlierHeader)
                                _SectionHeader(
                                  title: l10n?.dr15Earlier ?? 'EARLIER',
                                ),
                              _NotificationTile(
                                notification: n,
                                timeLabel: isToday
                                    ? _formatTime(n.createdAt)
                                    : _formatEarlierTime(
                                        n.createdAt,
                                        now,
                                        l10n,
                                      ),
                                onTap: () => _handleTap(context, ref, n),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _handleTap(
    BuildContext context,
    WidgetRef ref,
    AppNotification n,
  ) {
    unawaited(ref.read(notificationsProvider.notifier).markAsRead(n.id));
    final normalized = normalizeNotificationDeepLink(n.deepLink);
    if (normalized != null && context.mounted) {
      context.push(normalized);
    }
  }

  static String _formatTime(DateTime dt) {
    final algiers = dt.toUtc().add(const Duration(hours: 1));
    final h = algiers.hour.toString().padLeft(2, '0');
    final m = algiers.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String _formatEarlierTime(
    DateTime dt,
    DateTime now,
    AppLocalizations? l10n,
  ) {
    final diff = now.difference(dt);
    if (diff.inDays <= 1) {
      return l10n?.dr15Yesterday ?? 'Yesterday';
    }
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[dt.weekday - 1];
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 5,
      itemBuilder: (_, __) => const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm),
        child: SkeletonBox(width: double.infinity, height: 72),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.timeLabel,
    required this.onTap,
  });

  final AppNotification notification;
  final String timeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, iconBg, iconColor) = _getIconData(notification.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.titleKey,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.ink,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              timeLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          if (!notification.isRead) ...[
                            const SizedBox(width: 6),
                            Container(
                              key: ValueKey(
                                'dr15_unread_dot_${notification.id}',
                              ),
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        notification.bodyKey,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static (IconData, Color, Color) _getIconData(String type) {
    return switch (type) {
      'info_requested' => (
          Icons.description_outlined,
          AppColors.warningSurface,
          AppColors.warning,
        ),
      'chat_message' => (
          Icons.chat_bubble_outline,
          AppColors.primarySurface,
          AppColors.primary,
        ),
      'deadline_reminder' || 'policy_expiry' => (
          Icons.access_time,
          AppColors.errorBg,
          AppColors.error,
        ),
      'tow_completed' || 'tow_offer' || 'tow_status' => (
          Icons.local_shipping_outlined,
          AppColors.successBg,
          AppColors.success,
        ),
      'subscription_expiry' || 'subscription_expiring' => (
          Icons.shield_outlined,
          AppColors.surfaceHover,
          AppColors.textSecondary,
        ),
      'claim_sent' || 'claim_approved' || 'status_changed' => (
          Icons.check,
          AppColors.successBg,
          AppColors.success,
        ),
      'evidence_added' => (
          Icons.add_photo_alternate_outlined,
          AppColors.primarySurface,
          AppColors.primary,
        ),
      _ => (
          Icons.notifications_none,
          AppColors.primarySurface,
          AppColors.primary,
        ),
    };
  }
}
