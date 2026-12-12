import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/home/presentation/screens/dr01_home_screen.dart';

Widget _buildHomeApp({
  required ProviderContainer container,
  Locale locale = const Locale('en'),
}) {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => const Dr01HomeScreen(),
      ),
      GoRoute(
        path: '/emergency',
        builder: (context, state) =>
            const Scaffold(body: Text('Emergency Screen')),
      ),
      GoRoute(
        path: '/camera',
        builder: (context, state) =>
            const Scaffold(body: Text('Camera Screen')),
      ),
      GoRoute(
        path: '/claims',
        builder: (context, state) =>
            const Scaffold(body: Text('Claims Screen')),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) =>
            const Scaffold(body: Text('Settings Screen')),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) =>
            const Scaffold(body: Text('Notifications Screen')),
      ),
    ],
  );

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: locale,
      theme: AppTheme.light(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
}

void main() {
  group('DR-01 Driver Home Screen', () {
    testWidgets('renders loading skeleton while data is fetching',
        (tester) async {
      final completer = Completer<HomeSummary>();
      final container = ProviderContainer(
        overrides: [
          homeSummaryProvider.overrideWith((ref) => completer.future),
        ],
      );

      await tester.pumpWidget(_buildHomeApp(container: container));
      await tester.pump();

      expect(find.text('Good morning'), findsNothing);
      expect(find.byType(Dr01HomeScreen), findsOneWidget);
    });

    testWidgets('renders error view with retry button on failure',
        (tester) async {
      var retried = false;
      final container = ProviderContainer(
        overrides: [
          homeSummaryProvider.overrideWith((ref) {
            if (!retried) {
              throw Exception('Network failed');
            }
            return const HomeSummary(userName: 'Amine');
          }),
        ],
      );

      await tester.pumpWidget(_buildHomeApp(container: container));
      await tester.pumpAndSettle();

      expect(find.textContaining('Network failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      retried = true;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Amine'), findsOneWidget);
    });

    testWidgets('renders full home state with seeded fake data',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();

      await tester.pumpWidget(_buildHomeApp(container: container));
      await tester.pumpAndSettle();

      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('Amine'), findsOneWidget);
      expect(find.text('I had an accident'), findsOneWidget);
      expect(find.text('Scene photos'), findsOneWidget);
      expect(find.text('Tow truck'), findsOneWidget);

      // Draft card
      expect(find.text('Continue your claim'), findsOneWidget);
      expect(find.text('Continue claim'), findsOneWidget);

      // Active claim
      expect(find.text('AT-2026-0148'), findsOneWidget);

      // Vehicle
      expect(find.text('Renault Clio'), findsOneWidget);
      expect(find.text('Policy verified'), findsOneWidget);

      // Subscription
      expect(find.textContaining('AcciTrack Plus'), findsOneWidget);
    });

    testWidgets('renders empty vehicle and empty claim states', (tester) async {
      final container = ProviderContainer(
        overrides: [
          homeSummaryProvider.overrideWith(
            (ref) => Future.value(
              const HomeSummary(
                userName: 'Amine',
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(_buildHomeApp(container: container));
      await tester.pumpAndSettle();

      expect(find.text('No active claims'), findsOneWidget);
      expect(find.text('No vehicle registered'), findsOneWidget);
      expect(find.text('Add Vehicle'), findsNothing);
      expect(find.text('My vehicles'), findsOneWidget);
    });

    testWidgets('displays OfflineBanner when isOffline is true',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          isOfflineProvider.overrideWith((ref) => true),
        ],
      );

      await tester.pumpWidget(_buildHomeApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBanner), findsOneWidget);
    });

    testWidgets('tapping Scene photos navigates to /camera', (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildHomeApp(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scene photos'));
      await tester.pumpAndSettle();

      expect(find.text('Camera Screen'), findsOneWidget);
    });
  });
}
