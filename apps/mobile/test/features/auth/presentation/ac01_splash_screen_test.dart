import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/auth/presentation/screens/ac01_splash_screen.dart';

Widget _buildSplashApp({
  required ProviderContainer container,
}) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Ac01SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) =>
            const Scaffold(body: Text('Onboarding Screen')),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const Scaffold(body: Text('Auth Screen')),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const Scaffold(body: Text('Home Screen')),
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
  group('AC-01 Splash Screen', () {
    testWidgets('renders branding and loading indicator initially',
        (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildSplashApp(container: container));
      await tester.pump();

      expect(find.text('AcciTrack'), findsOneWidget);
      expect(
        find.text('Digital Accident & Insurance Companion'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.shield_outlined), findsOneWidget);

      // Drain pending bootstrap delay timer before exiting test
      await tester.pump(const Duration(milliseconds: 3100));
      await tester.pumpAndSettle();
    });

    testWidgets('displays error and retry button when bootstrap fails',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          shouldSimulateBootstrapErrorProvider.overrideWith((ref) => true),
        ],
      );

      await tester.pumpWidget(_buildSplashApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(
        find.text('Failed to start AcciTrack. Please verify your connection.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('navigates to /onboarding on success when first launch',
        (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildSplashApp(container: container));
      await tester.pumpAndSettle();

      expect(find.text('Onboarding Screen'), findsOneWidget);
    });
  });
}
