import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/domain/user_role.dart';

class RoleShellScaffold extends ConsumerWidget {
  const RoleShellScaffold({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    final l10n = AppLocalizations.of(context)!;
    final isProto = const AppEnv().isProto;
    final location = GoRouterState.of(context).uri.path;

    final (items, currentIndex, onTabSelected) = _buildNavigation(
      context,
      role,
      location,
      l10n,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          switch (role) {
            UserRole.driver => l10n.roleDriver,
            UserRole.adjuster => l10n.roleAdjuster,
            UserRole.towDriver => l10n.roleTowDriver,
            UserRole.admin => l10n.roleAdmin,
            UserRole.platformAdmin => 'Platform Admin',
          },
        ),
        actions: [
          if (isProto) ...[
            IconButton(
              icon: const Icon(Icons.palette_outlined),
              tooltip: l10n.galleryTitle,
              onPressed: () => context.push('/gallery'),
            ),
            PopupMenuButton<UserRole>(
              icon: const Icon(Icons.switch_account),
              tooltip: 'Switch Role (Proto)',
              initialValue: role,
              onSelected: (newRole) {
                ref.read(currentRoleProvider.notifier).switchRole(newRole);
                final initialPath = switch (newRole) {
                  UserRole.driver => '/home',
                  UserRole.adjuster => '/staff/queue',
                  UserRole.towDriver => '/tow-op/jobs',
                  UserRole.admin => '/admin/stats',
                  UserRole.platformAdmin => '/admin/stats',
                };
                context.go(initialPath);
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: UserRole.driver,
                  child: Text(l10n.roleDriver),
                ),
                PopupMenuItem(
                  value: UserRole.adjuster,
                  child: Text(l10n.roleAdjuster),
                ),
                PopupMenuItem(
                  value: UserRole.towDriver,
                  child: Text(l10n.roleTowDriver),
                ),
                PopupMenuItem(
                  value: UserRole.admin,
                  child: Text(l10n.roleAdmin),
                ),
              ],
            ),
          ],
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: (code) {
              ref
                  .read(localeControllerProvider.notifier)
                  .setLocale(Locale(code));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'ar', child: Text('العربية')),
              const PopupMenuItem(value: 'fr', child: Text('Français')),
              const PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTabSelected,
        items: items,
      ),
    );
  }

  (List<BottomNavigationBarItem>, int, void Function(int)) _buildNavigation(
    BuildContext context,
    UserRole role,
    String location,
    AppLocalizations l10n,
  ) {
    switch (role) {
      case UserRole.driver:
        final routes = [
          '/home',
          '/claims',
          '/emergency',
          '/storage',
          '/settings',
        ];
        var index = routes.indexWhere((r) => location.startsWith(r));
        if (index < 0) index = 0;

        return (
          [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: l10n.tabHome,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.description_outlined),
              activeIcon: const Icon(Icons.description),
              label: l10n.tabClaims,
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(4),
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
              label: l10n.tabEmergency,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.photo_library_outlined),
              activeIcon: const Icon(Icons.photo_library),
              label: l10n.tabStorage,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              activeIcon: const Icon(Icons.settings),
              label: l10n.tabSettings,
            ),
          ],
          index,
          (i) => context.go(routes[i]),
        );

      case UserRole.adjuster:
        final routes = ['/staff/queue', '/staff/inbox', '/staff/settings'];
        var index = routes.indexWhere((r) => location.startsWith(r));
        if (index < 0) index = 0;

        return (
          [
            BottomNavigationBarItem(
              icon: const Icon(Icons.inbox_outlined),
              activeIcon: const Icon(Icons.inbox),
              label: l10n.tabQueue,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.chat_bubble_outline),
              activeIcon: const Icon(Icons.chat_bubble),
              label: l10n.tabInbox,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              activeIcon: const Icon(Icons.settings),
              label: l10n.tabSettings,
            ),
          ],
          index,
          (i) => context.go(routes[i]),
        );

      case UserRole.towDriver:
        final routes = ['/tow-op/jobs', '/tow-op/history', '/tow-op/settings'];
        var index = routes.indexWhere((r) => location.startsWith(r));
        if (index < 0) index = 0;

        return (
          [
            BottomNavigationBarItem(
              icon: const Icon(Icons.local_shipping_outlined),
              activeIcon: const Icon(Icons.local_shipping),
              label: l10n.tabJobs,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history_outlined),
              activeIcon: const Icon(Icons.history),
              label: l10n.tabHistory,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              activeIcon: const Icon(Icons.settings),
              label: l10n.tabSettings,
            ),
          ],
          index,
          (i) => context.go(routes[i]),
        );

      case UserRole.admin:
      case UserRole.platformAdmin:
        final routes = ['/admin/stats', '/admin/cases', '/admin/settings'];
        var index = routes.indexWhere((r) => location.startsWith(r));
        if (index < 0) index = 0;

        return (
          [
            BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_outlined),
              activeIcon: const Icon(Icons.bar_chart),
              label: l10n.tabStats,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.folder_outlined),
              activeIcon: const Icon(Icons.folder),
              label: l10n.tabCases,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              activeIcon: const Icon(Icons.settings),
              label: l10n.tabSettings,
            ),
          ],
          index,
          (i) => context.go(routes[i]),
        );
    }
  }
}
