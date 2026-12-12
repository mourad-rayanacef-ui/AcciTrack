import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/presentation/screens/dr09_office_visit_screen.dart';

void main() {
  Widget buildTestableWidget({String claimId = 'clm_02'}) {
    return ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Dr09OfficeVisitScreen(claimId: claimId),
      ),
    );
  }

  group('DR-09 Office Visit Screen', () {
    testWidgets('renders appointment details and document checklist',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Office visit'), findsOneWidget);
      expect(find.text('Agency details'), findsOneWidget);
      expect(find.text('Documents to bring'), findsOneWidget);
      expect(find.text('Acknowledge appointment'), findsOneWidget);
    });
  });
}
