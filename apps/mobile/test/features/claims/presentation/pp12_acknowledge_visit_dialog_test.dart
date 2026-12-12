import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/presentation/widgets/pp12_acknowledge_visit_dialog.dart';

void main() {
  Widget buildTestableWidget() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Pp12AcknowledgeVisitDialog.show(context),
            child: const Text('Show Dialog'),
          ),
        ),
      ),
    );
  }

  group('PP-12 Acknowledge Visit Dialog', () {
    testWidgets('renders visit confirmation dialog and actions',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Confirm appointment'), findsOneWidget);
      expect(find.text('I confirm'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(
        find.text('Confirm appointment'),
        findsNothing,
      );
    });
  });
}
