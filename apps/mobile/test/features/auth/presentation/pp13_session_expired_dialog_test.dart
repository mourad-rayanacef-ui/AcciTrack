import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/presentation/widgets/pp13_session_expired_dialog.dart';

void main() {
  Widget buildTestableWidget() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Pp13SessionExpiredDialog.show(context),
            child: const Text('Show Dialog'),
          ),
        ),
      ),
    );
  }

  group('PP-13 Session Expired Dialog', () {
    testWidgets('renders expiry notice and login again button',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Session expired'), findsOneWidget);
      expect(find.text('Log in again'), findsOneWidget);

      await tester.tap(find.text('Log in again'));
      await tester.pumpAndSettle();

      expect(find.text('Session expired'), findsNothing);
    });
  });
}
