import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/home/application/emergency_providers.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/home/presentation/screens/dr02_emergency_screen.dart';

Widget _buildEmergencyApp({
  required ProviderContainer container,
  Locale locale = const Locale('en'),
}) {
  final router = GoRouter(
    initialLocation: '/emergency',
    routes: [
      GoRoute(
        path: '/emergency',
        builder: (context, state) => const Dr02EmergencyScreen(),
      ),
      GoRoute(
        path: '/camera',
        builder: (context, state) =>
            const Scaffold(body: Text('Camera Screen')),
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
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
}

void main() {
  group('DR-02 Emergency Help Screen', () {
    testWidgets('renders alert, emergency numbers, and checklist',
        (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildEmergencyApp(container: container));
      await tester.pumpAndSettle();

      expect(find.text('Emergency help'), findsOneWidget);
      expect(
        find.textContaining('If you are in danger'),
        findsOneWidget,
      );
      expect(find.text('17'), findsOneWidget);
      expect(find.text('1055'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('115'), findsOneWidget);
      expect(find.text('What to do now'), findsOneWidget);
      expect(find.text('Take scene photos'), findsOneWidget);
      expect(find.text('Request a tow'), findsOneWidget);
    });

    testWidgets('tapping emergency card triggers call launcher',
        (tester) async {
      String? dialed;
      final container = ProviderContainer(
        overrides: [
          callLauncherProvider.overrideWithValue((number) => dialed = number),
        ],
      );

      await tester.pumpWidget(_buildEmergencyApp(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('17'));
      expect(dialed, '17');

      await tester.tap(find.text('1055'));
      expect(dialed, '1055');
    });

    testWidgets('Take scene photos navigates to camera', (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildEmergencyApp(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Take scene photos'));
      await tester.pumpAndSettle();

      expect(find.text('Camera Screen'), findsOneWidget);
    });

    testWidgets('Request a tow when offline opens PP-08 offline sheet',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          isOfflineProvider.overrideWith((ref) => true),
        ],
      );

      await tester.pumpWidget(_buildEmergencyApp(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Request a tow'));
      await tester.pumpAndSettle();

      expect(find.text('No connection'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('tapping checklist step toggles completion via EmergencyCubit',
        (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(_buildEmergencyApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsNothing);
      await tester.tap(
        find.byKey(const ValueKey('emergency_checklist_step_1')),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('emergency_checklist_step_1')),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsNothing);
    });
  });
}
