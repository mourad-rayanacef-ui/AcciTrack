import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/settings/presentation/widgets/pp15_delete_account_dialog.dart';

void main() {
  String? returnedResult;

  Widget buildTestableWidget() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              returnedResult = await Pp15DeleteAccountDialog.show(context);
            },
            child: const Text('Show Dialog'),
          ),
        ),
      ),
    );
  }

  group('PP-15 Delete Account Dialog', () {
    testWidgets(
        'renders warning and keeps delete button disabled until keyword typed',
        (tester) async {
      returnedResult = null;
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Delete account?'), findsOneWidget);
      expect(find.text('Delete my account'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Verify Delete button is disabled initially
      final deleteBtnFinder =
          find.widgetWithText(AppButton, 'Delete my account');
      expect(tester.widget<AppButton>(deleteBtnFinder).onPressed, isNull);

      // Type wrong keyword
      await tester.enterText(find.byType(TextField), 'WRONG');
      await tester.pumpAndSettle();
      expect(tester.widget<AppButton>(deleteBtnFinder).onPressed, isNull);

      // Type correct keyword: DELETE
      await tester.enterText(find.byType(TextField), 'DELETE');
      await tester.pumpAndSettle();
      expect(tester.widget<AppButton>(deleteBtnFinder).onPressed, isNotNull);

      // Tap Delete button
      await tester.tap(deleteBtnFinder);
      await tester.pumpAndSettle();

      expect(find.text('Delete account?'), findsNothing);
      expect(returnedResult, equals('DELETE'));
    });
  });
}
