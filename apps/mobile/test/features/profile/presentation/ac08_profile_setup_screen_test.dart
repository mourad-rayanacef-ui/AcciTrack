import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/profile/application/profile_providers.dart';
import 'package:mobile/features/profile/data/repositories/fake_profile_repository.dart';
import 'package:mobile/features/profile/presentation/screens/ac08_profile_setup_screen.dart';

void main() {
  Widget buildTestWidget({FakeProfileRepository? repo}) {
    final router = GoRouter(
      initialLocation: '/profile/setup',
      routes: [
        GoRoute(
          path: '/profile/setup',
          builder: (context, state) => const Ac08ProfileSetupScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) =>
              const Scaffold(body: Text('Home Screen')),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        if (repo != null) profileRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  group('Ac08ProfileSetupScreen', () {
    testWidgets('renders title, name field and language chips', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Ac08ProfileSetupScreen), findsOneWidget);
      expect(find.text('Complete Profile'), findsNWidgets(2)); // AppBar + title
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Preferred Language'), findsOneWidget);
      expect(find.text('العربية'), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Continue to App'), findsOneWidget);
    });

    testWidgets('validates full name and rejects short input', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Enter short name 'A'
      await tester.enterText(find.byType(TextField), 'A');
      await tester.tap(find.text('Continue to App'));
      await tester.pumpAndSettle();

      expect(
        find.text('Please enter a valid full name (at least 2 characters)'),
        findsOneWidget,
      );
    });

    testWidgets('submits profile with valid name and selected language',
        (tester) async {
      final repo = FakeProfileRepository();
      await tester.pumpWidget(buildTestWidget(repo: repo));
      await tester.pumpAndSettle();

      // Select French
      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();

      // Enter valid name
      await tester.enterText(find.byType(TextField), 'Yacine Djebar');
      await tester.tap(find.text('Continue to App'));
      await tester.pumpAndSettle();

      expect(find.text('Home Screen'), findsOneWidget);

      final profileResult = await repo.getProfile('current_user');
      expect(profileResult.isOk, isTrue);
      expect(profileResult.valueOrNull?.displayName, equals('Yacine Djebar'));
      expect(profileResult.valueOrNull?.locale, equals('fr'));
      expect(profileResult.valueOrNull?.isCompleted, isTrue);
    });
  });
}
