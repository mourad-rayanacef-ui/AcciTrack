import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/settings/presentation/screens/dr17_edit_profile_screen.dart';

void main() {
  Widget buildTestableWidget() {
    return const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Dr17EditProfileScreen(),
      ),
    );
  }

  group('DR-17 Edit Profile Screen', () {
    testWidgets('renders profile fields and saves edits', (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Edit profile'), findsOneWidget);
      expect(find.text('Amine Belkacem'), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);

      // Edit name
      final nameField = find.byType(TextField).first;
      await tester.enterText(nameField, 'Amine Belkacem Updated');
      await tester.pump();

      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(find.text('Profile updated successfully.'), findsOneWidget);
    });
  });
}
