import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/features/auth/presentation/screens/ac02_language_intro_screen.dart';

Widget _buildOnboardingApp({required ProviderContainer container}) {
  final router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const Ac02LanguageIntroScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const Scaffold(body: Text('Login Screen')),
      ),
    ],
  );

  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (context, ref, child) {
        final locale = ref.watch(localeControllerProvider);
        return MaterialApp.router(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        );
      },
    ),
  );
}

void main() {
  group('AC-02 Language and Intro Screen', () {
    testWidgets('renders language choices and switches locale', (tester) async {
      final container = ProviderContainer(
        overrides: [
          localeControllerProvider.overrideWith(
            (ref) => LocaleController(const Locale('en')),
          ),
        ],
      );

      await tester.pumpWidget(_buildOnboardingApp(container: container));
      await tester.pumpAndSettle();

      expect(find.text('Choose your language'), findsOneWidget);
      expect(find.text('Instant Declaration'), findsOneWidget);
      expect(find.text('Verified Evidence'), findsOneWidget);
      expect(find.text('Track in Real-time'), findsOneWidget);

      // Switch to Arabic
      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();

      expect(
        container.read(localeControllerProvider).languageCode,
        'ar',
      );
      expect(find.text('اختر لغتك المفضلة'), findsOneWidget);

      // Switch to French
      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();

      expect(
        container.read(localeControllerProvider).languageCode,
        'fr',
      );
      expect(find.text('Choisissez votre langue'), findsOneWidget);
    });

    testWidgets('continue button navigates to /auth', (tester) async {
      final container = ProviderContainer(
        overrides: [
          localeControllerProvider.overrideWith(
            (ref) => LocaleController(const Locale('en')),
          ),
        ],
      );

      await tester.pumpWidget(_buildOnboardingApp(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Login Screen'), findsOneWidget);
    });
  });
}
