import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/presentation/screens/dr05_claims_screen.dart';

void main() {
  Widget buildTestableWidget() {
    return const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Dr05ClaimsScreen(),
      ),
    );
  }

  group('DR-05 Claims Screen', () {
    testWidgets('renders tabs, claims list and new claim FAB', (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('My claims'), findsOneWidget);
      expect(find.text('In progress'), findsOneWidget);
      expect(find.text('Closed'), findsOneWidget);
      expect(find.text('New claim'), findsOneWidget);

      // Verify at least one claim is shown from FakeClaimsRepository
      expect(find.text('AT-2026-0148'), findsOneWidget);

      // Switch to Closed tab
      await tester.tap(find.text('Closed'));
      await tester.pumpAndSettle();

      expect(find.text('ACC-2026-000102'), findsOneWidget);
    });
  });
}
