import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/settings/presentation/screens/dr18_privacy_screen.dart';

void main() {
  Widget buildTestableWidget() {
    return const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Dr18PrivacyScreen(),
      ),
    );
  }

  group('DR-18 Privacy & Data Screen', () {
    testWidgets('renders export, clear cache and delete account actions',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Privacy & data'), findsOneWidget);
      expect(find.text('Export my data'), findsOneWidget);
      expect(find.text('Local cache'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(find.text('Delete my account'), findsWidgets);

      await tester.tap(find.text('Request an export'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Export request queued'), findsOneWidget);

      await tester.tap(find.text('Clear cache'));
      await tester.pumpAndSettle();
      expect(find.text('Local cache cleared.'), findsOneWidget);
    });
  });
}
