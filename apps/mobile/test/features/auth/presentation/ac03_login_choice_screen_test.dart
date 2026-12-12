import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/auth/presentation/screens/ac03_login_choice_screen.dart';
import 'package:mobile/shared/domain/user_role.dart';

Widget _buildLoginChoiceApp({required ProviderContainer container}) {
  final router = GoRouter(
    initialLocation: '/auth',
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const Ac03LoginChoiceScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const Scaffold(body: Text('Home Screen')),
      ),
      GoRoute(
        path: '/staff/queue',
        builder: (context, state) => const Scaffold(body: Text('Staff Queue')),
      ),
      GoRoute(
        path: '/emergency',
        builder: (context, state) =>
            const Scaffold(body: Text('Emergency Screen')),
      ),
    ],
  );

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
}

void main() {
  group('AC-03 Login Choice Screen', () {
    testWidgets('renders choice cards and emergency banner', (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildLoginChoiceApp(container: container));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to AcciTrack'), findsOneWidget);
      expect(find.text('Driver Phone Sign-in'), findsOneWidget);
      expect(find.text('Company ID Sign-in'), findsOneWidget);
      expect(find.text('Emergency Help'), findsOneWidget);
    });

    testWidgets('tapping phone sign-in sets driver session and goes to /home',
        (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildLoginChoiceApp(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Driver Phone Sign-in'));
      await tester.pumpAndSettle();

      final session = container.read(sessionProvider);
      expect(session.isAuthenticated, isTrue);
      expect(session.role, UserRole.driver);
      expect(find.text('Home Screen'), findsOneWidget);
    });

    testWidgets(
        'tapping company ID sets adjuster session and goes to /staff/queue',
        (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildLoginChoiceApp(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Company ID Sign-in'));
      await tester.pumpAndSettle();

      final session = container.read(sessionProvider);
      expect(session.isAuthenticated, isTrue);
      expect(session.role, UserRole.adjuster);
      expect(find.text('Staff Queue'), findsOneWidget);
    });

    testWidgets('tapping emergency action navigates to /emergency',
        (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildLoginChoiceApp(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Emergency Help'));
      await tester.pumpAndSettle();

      expect(find.text('Emergency Screen'), findsOneWidget);
    });
  });
}
