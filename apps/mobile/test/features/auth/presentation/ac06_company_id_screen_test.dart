import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/application/auth_facade.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:mobile/features/auth/presentation/screens/ac06_company_id_screen.dart';

void main() {
  Widget buildTestWidget({required AuthFacade facade}) {
    return ProviderScope(
      overrides: [
        authFacadeProvider.overrideWithValue(facade),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Ac06CompanyIdScreen(),
      ),
    );
  }

  group('Ac06CompanyIdScreen', () {
    testWidgets('renders title, inputs, forgot code and sign in button',
        (tester) async {
      final repo = FakeAuthRepository();
      final facade = AuthFacade(repository: repo);

      await tester.pumpWidget(buildTestWidget(facade: facade));
      await tester.pumpAndSettle();

      expect(find.byType(Ac06CompanyIdScreen), findsOneWidget);
      expect(find.text('Sign in with Company ID'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Forgot your access code?'), findsOneWidget);
    });

    testWidgets('rejects company ID containing @ symbol', (tester) async {
      final repo = FakeAuthRepository();
      final facade = AuthFacade(repository: repo);

      await tester.pumpWidget(buildTestWidget(facade: facade));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.first, 'user@domain.com');
      await tester.enterText(fields.last, '123456');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.textContaining('cannot contain @'), findsOneWidget);
    });

    testWidgets('tapping forgot access code shows bottom sheet info',
        (tester) async {
      final repo = FakeAuthRepository();
      final facade = AuthFacade(repository: repo);

      await tester.pumpWidget(buildTestWidget(facade: facade));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forgot your access code?'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('fleet manager or insurance company'),
        findsOneWidget,
      );
      expect(find.text('Close'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.text('Close'), findsNothing);
    });
  });
}
