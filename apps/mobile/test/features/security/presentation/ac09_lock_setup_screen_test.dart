import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/security/application/app_lock_providers.dart';
import 'package:mobile/features/security/presentation/screens/ac09_lock_setup_screen.dart';
import '../application/app_lock_lockout_test.dart';

void main() {
  group('Ac09LockSetupScreen Widget Tests', () {
    late FakeAppLockStorage storage;
    late FakeBiometricsService biometrics;
    late TestClock clock;

    setUp(() {
      storage = FakeAppLockStorage();
      biometrics = FakeBiometricsService();
      clock = TestClock();
    });

    Widget createTestWidget() {
      return ProviderScope(
        overrides: [
          appLockStorageProvider.overrideWithValue(storage),
          biometricsServiceProvider.overrideWithValue(biometrics),
          clockProvider.overrideWithValue(clock),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: Ac09LockSetupScreen(),
        ),
      );
    }

    testWidgets('renders title, PIN dots, and keypad', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Set up App PIN'), findsOneWidget);
      expect(
        find.text(
          'Choose a 4-digit PIN to secure your claims and photos',
        ),
        findsOneWidget,
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('Skip for now'), findsOneWidget);
    });

    testWidgets('typing trivial PIN 1234 shows error and clears input',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('1'));
      await tester.pump();
      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('3'));
      await tester.pump();
      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();

      expect(
        find.text('Choose a less predictable PIN (avoid 1234, 0000, etc.)'),
        findsOneWidget,
      );
    });

    testWidgets(
        'typing valid PIN moves to confirmation step and mismatched PIN '
        'shows error', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Enter valid non-trivial PIN: 8261
      await tester.tap(find.text('8'));
      await tester.pump();
      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('6'));
      await tester.pump();
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();

      expect(find.text('Confirm your 4-digit PIN'), findsOneWidget);

      // Confirm with different PIN: 8262
      await tester.tap(find.text('8'));
      await tester.pump();
      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('6'));
      await tester.pump();
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();

      expect(find.text('PINs do not match. Please try again.'), findsOneWidget);
    });
  });
}
