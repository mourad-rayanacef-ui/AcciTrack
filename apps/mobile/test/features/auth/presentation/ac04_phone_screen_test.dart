import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/application/auth_facade.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:mobile/features/auth/presentation/screens/ac04_phone_screen.dart';

void main() {
  Widget buildTestWidget({AuthFacade? facade}) {
    final repo = FakeAuthRepository();
    final effectiveFacade = facade ?? AuthFacade(repository: repo);

    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        authFacadeProvider.overrideWithValue(effectiveFacade),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Ac04PhoneScreen(),
      ),
    );
  }

  group('Ac04PhoneScreen', () {
    testWidgets('renders title, phone input and send button', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Ac04PhoneScreen), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('+213'), findsOneWidget);
      expect(find.text('Send Code'), findsOneWidget);
    });

    testWidgets('shows validation error on invalid phone entry',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '021123456');
      await tester.tap(find.text('Send Code'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('valid Algerian mobile number'),
        findsOneWidget,
      );
    });
  });
}
