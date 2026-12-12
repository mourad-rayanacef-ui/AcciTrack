import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/tow_request/presentation/widgets/pp18_tow_rate_sheet.dart';

void main() {
  Widget buildTestableWidget() {
    return const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('en'),
      home: Scaffold(
        body: Pp18TowRateSheet(),
      ),
    );
  }

  group('PP-18 Tow Rate Sheet', () {
    testWidgets('renders operator name, stars, chips and submit button',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('How was Karim B.?'), findsOneWidget);
      expect(find.text('TR-2026-0194 · Algiers Centre'), findsOneWidget);
      expect(find.text('On time'), findsOneWidget);
      expect(find.text('Polite'), findsOneWidget);
      expect(find.text('Send rating'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    });
  });
}
