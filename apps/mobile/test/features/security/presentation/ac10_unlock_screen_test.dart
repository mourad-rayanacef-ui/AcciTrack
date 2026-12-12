import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/security/application/app_lock_providers.dart';
import 'package:mobile/features/security/domain/services/pin_hasher.dart';
import 'package:mobile/features/security/presentation/screens/ac10_unlock_screen.dart';
import '../application/app_lock_lockout_test.dart';

void main() {
  group('Ac10UnlockScreen Widget Tests', () {
    late FakeAppLockStorage storage;
    late FakeBiometricsService biometrics;
    late TestClock clock;

    setUp(() async {
      storage = FakeAppLockStorage();
      biometrics = FakeBiometricsService();
      clock = TestClock();

      // Seed valid PIN: 9482
      const pin = '9482';
      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hashPin(pin, salt);
      await storage.savePinData(
        hash: hash,
        salt: salt,
        enableBiometrics: true,
      );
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
          home: Ac10UnlockScreen(),
        ),
      );
    }

    testWidgets('renders title, dots, keypad, and forgot pin link',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Enter your PIN'), findsOneWidget);
      expect(find.text('Unlock AcciTrack to continue'), findsOneWidget);
      expect(find.text('Forgot PIN?'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('wrong PIN shows error and remaining attempts', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Enter wrong PIN: 0001
      await tester.tap(find.text('0'));
      await tester.pump();
      await tester.tap(find.text('0'));
      await tester.pump();
      await tester.tap(find.text('0'));
      await tester.pump();
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Incorrect PIN'), findsOneWidget);
      expect(find.textContaining('2 attempts remaining'), findsOneWidget);
    });

    testWidgets(
        'forgot PIN shows confirmation dialog with sign out and reset action',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forgot PIN?'));
      await tester.pumpAndSettle();

      expect(find.text('Reset PIN by signing out?'), findsOneWidget);
      expect(
        find.textContaining(
          'For your security, resetting your PIN requires signing in again',
        ),
        findsOneWidget,
      );
      expect(find.text('Sign out and reset'), findsOneWidget);
    });
  });
}
