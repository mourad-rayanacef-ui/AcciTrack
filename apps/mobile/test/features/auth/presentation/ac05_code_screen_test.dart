import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/application/auth_facade.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:mobile/features/auth/presentation/screens/ac05_code_screen.dart';

void main() {
  Widget buildTestWidget({required AuthFacade facade}) {
    return ProviderScope(
      overrides: [
        authFacadeProvider.overrideWithValue(facade),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Ac05CodeScreen(autoStartTimer: false),
      ),
    );
  }

  group('Ac05CodeScreen', () {
    testWidgets('renders code verification screen with countdown and inputs',
        (tester) async {
      final repo = FakeAuthRepository();
      final facade = AuthFacade(repository: repo);
      await facade.sendVerificationCode('0550123456');

      await tester.pumpWidget(buildTestWidget(facade: facade));
      await tester.pumpAndSettle();

      expect(find.byType(Ac05CodeScreen), findsOneWidget);
      expect(find.text('Verify Code'), findsOneWidget);
      expect(find.textContaining('+213550123456'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Verify'), findsOneWidget);
    });

    testWidgets('shows error on incorrect code', (tester) async {
      final repo = FakeAuthRepository();
      final facade = AuthFacade(repository: repo);
      await facade.sendVerificationCode('0550123456');

      await tester.pumpWidget(buildTestWidget(facade: facade));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '000000');
      await tester.pumpAndSettle();

      expect(find.textContaining('Incorrect code'), findsOneWidget);
    });
  });
}
