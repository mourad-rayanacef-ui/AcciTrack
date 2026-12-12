import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/tow_request/presentation/widgets/pp16_tow_contacting_sheet.dart';

void main() {
  Widget buildTestableWidget() {
    return const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('en'),
      home: Scaffold(
        body: Pp16TowContactingSheet(),
      ),
    );
  }

  group('PP-16 Tow Contacting Sheet', () {
    testWidgets('renders contacting operator title, timer, and cancel action',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Contacting Karim B.'), findsOneWidget);
      expect(find.text('Atlas Dépannage · 12 min away'), findsOneWidget);
      expect(find.text('Operator 1 of 3'), findsOneWidget);
      expect(find.text('Cancel request'), findsOneWidget);
    });
  });
}
