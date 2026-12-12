import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/core/widgets/design_gallery_screen.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/home/presentation/screens/dr01_home_screen.dart';
import 'package:mobile/shared/domain/user_role.dart';

Widget _buildApp(ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (context, ref, child) {
        final router = ref.watch(appRouterProvider);
        return MaterialApp.router(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        );
      },
    ),
  );
}

void main() {
  group('Routing and Role Shells', () {
    testWidgets('Driver role loads Home with 5 bottom navigation tabs',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          currentRoleProvider.overrideWith(
            (ref) => RoleController(),
          ),
          sessionProvider.overrideWith(
            (ref) => SessionNotifier(
              ref,
              const AuthSession(
                isAuthenticated: true,
                hasCompletedOnboarding: true,
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.byType(Dr01HomeScreen), findsOneWidget);
      final navBar = tester.widget<BottomNavigationBar>(
        find.byType(BottomNavigationBar),
      );
      expect(navBar.items.length, 5);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Claims'), findsOneWidget);
      expect(find.text('Emergency'), findsOneWidget);
      expect(find.text('Storage'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Adjuster role switches shell to 3 queue/inbox/settings tabs',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          currentRoleProvider.overrideWith(
            (ref) => RoleController(UserRole.adjuster),
          ),
          sessionProvider.overrideWith(
            (ref) => SessionNotifier(
              ref,
              const AuthSession(
                isAuthenticated: true,
                role: UserRole.adjuster,
                hasCompletedOnboarding: true,
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.text('AD-01 Claims Queue'), findsOneWidget);
      final navBar = tester.widget<BottomNavigationBar>(
        find.byType(BottomNavigationBar),
      );
      expect(navBar.items.length, 3);
      expect(find.text('Queue'), findsOneWidget);
      expect(find.text('Inbox'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Tow Driver role switches shell to jobs/history/settings',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          currentRoleProvider.overrideWith(
            (ref) => RoleController(UserRole.towDriver),
          ),
          sessionProvider.overrideWith(
            (ref) => SessionNotifier(
              ref,
              const AuthSession(
                isAuthenticated: true,
                role: UserRole.towDriver,
                hasCompletedOnboarding: true,
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.text('TD-01 Jobs'), findsOneWidget);
      final navBar = tester.widget<BottomNavigationBar>(
        find.byType(BottomNavigationBar),
      );
      expect(navBar.items.length, 3);
      expect(find.text('Jobs'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Admin role switches shell to stats/cases/settings',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          currentRoleProvider.overrideWith(
            (ref) => RoleController(UserRole.admin),
          ),
          sessionProvider.overrideWith(
            (ref) => SessionNotifier(
              ref,
              const AuthSession(
                isAuthenticated: true,
                role: UserRole.admin,
                hasCompletedOnboarding: true,
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      expect(find.text('ADM-01 Statistics'), findsOneWidget);
      final navBar = tester.widget<BottomNavigationBar>(
        find.byType(BottomNavigationBar),
      );
      expect(navBar.items.length, 3);
      expect(find.text('Statistics'), findsOneWidget);
      expect(find.text('Cases'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Tapping gallery icon opens DesignGalleryScreen',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          sessionProvider.overrideWith(
            (ref) => SessionNotifier(
              ref,
              const AuthSession(
                isAuthenticated: true,
                hasCompletedOnboarding: true,
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(_buildApp(container));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.palette_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(DesignGalleryScreen), findsOneWidget);
    });
  });
}
