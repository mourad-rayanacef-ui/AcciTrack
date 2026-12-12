import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/profile/application/profile_providers.dart';
import 'package:mobile/features/profile/presentation/screens/ac07_consent_screen.dart';

void main() {
  Widget buildTestWidget({ConsentState? initialConsent}) {
    return ProviderScope(
      overrides: [
        if (initialConsent != null)
          consentStateProvider.overrideWith((ref) {
            final n = ConsentNotifier();
            if (initialConsent.agreedToTerms) {
              n.setAgreedToTerms(agreed: true);
            }
            if (initialConsent.analyticsConsent) {
              n.setAnalyticsConsent(analytics: true);
            }
            return n;
          }),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Ac07ConsentScreen(),
      ),
    );
  }

  group('Ac07ConsentScreen', () {
    testWidgets('renders title, terms body and checkboxes', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Ac07ConsentScreen), findsOneWidget);
      expect(find.text('Consent & Privacy'), findsNWidgets(2)); // AppBar + body
      expect(
        find.text('Privacy Policy & Law 18-07 Compliance'),
        findsOneWidget,
      );
      expect(find.text('v1'), findsOneWidget);
      expect(find.byType(Checkbox), findsNWidgets(2)); // Terms + Analytics
      expect(find.text('Accept & Continue'), findsOneWidget);
      expect(find.text('Decline & Exit'), findsOneWidget);
    });

    testWidgets('accept button is disabled until checkbox is checked',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final acceptButtonFinder =
          find.widgetWithText(AppButton, 'Accept & Continue');
      final appButton = tester.widget<AppButton>(acceptButtonFinder);
      expect(appButton.onPressed, isNull);

      // Tap terms checkbox
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      final appButtonEnabled = tester.widget<AppButton>(acceptButtonFinder);
      expect(appButtonEnabled.onPressed, isNotNull);
    });

    testWidgets('toggling analytics checkbox updates analytics option',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final analyticsCheckbox = find.byType(Checkbox).last;
      expect(tester.widget<Checkbox>(analyticsCheckbox).value, isFalse);

      await tester.tap(analyticsCheckbox);
      await tester.pumpAndSettle();

      expect(tester.widget<Checkbox>(analyticsCheckbox).value, isTrue);
    });
  });
}
