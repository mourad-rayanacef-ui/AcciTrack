import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/settings/presentation/screens/dr16_settings_screen.dart';

void main() {
  Widget buildTestableWidget() {
    return const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Dr16SettingsScreen(),
      ),
    );
  }

  group('DR-16 Settings Screen', () {
    testWidgets('renders profile header, settings sections and logout button',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Amine Belkacem'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('My vehicles'), findsOneWidget);
      expect(find.text('My subscription'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Upload on Wi-Fi only'), findsOneWidget);
      expect(find.text('Storage lock & PIN'), findsOneWidget);
      final privacyFinder = find.text('Privacy & data');
      await tester.scrollUntilVisible(privacyFinder, 200);
      expect(privacyFinder, findsOneWidget);
      expect(find.text('Help & about'), findsOneWidget);

      final logoutFinder = find.text('Log out');
      await tester.scrollUntilVisible(logoutFinder, 200);
      expect(logoutFinder, findsOneWidget);

      // Verify Wi-Fi switch exists
      expect(find.byType(Switch), findsOneWidget);
    });
  });
}
