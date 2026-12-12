import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/presentation/screens/pp01_claim_form_sheet.dart';
import 'package:mobile/features/claims/presentation/widgets/pp02_save_exit_dialog.dart';

void main() {
  Widget buildTestableWidget({String? draftId}) {
    return ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Pp01ClaimFormSheet(draftId: draftId),
      ),
    );
  }

  group('PP-01 Claim Form Sheet', () {
    testWidgets('renders initial step 1 and advances to step 2',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      // Check header and step indicator
      expect(find.text('New claim'), findsOneWidget);
      expect(
        find.text('Step 1 of 11 · Saved on this device'),
        findsOneWidget,
      );
      expect(find.text('Your vehicle'), findsOneWidget);

      // Verify Next button exists
      final nextButton = find.text('Next');
      expect(nextButton, findsOneWidget);

      // Tap Next to advance to step 2
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Verify step 2 is displayed
      expect(
        find.text('Step 2 of 11 · Saved on this device'),
        findsOneWidget,
      );
      expect(find.text('The accident'), findsOneWidget);

      // Verify Back button exists on step 2
      final backButton = find.text('Back');
      expect(backButton, findsOneWidget);

      // Tap Back to return to step 1
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Step 1 of 11 · Saved on this device'),
        findsOneWidget,
      );
    });

    testWidgets('tapping close icon opens PP-02 Save and Exit dialog',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      final closeButton = find.byIcon(Icons.close);
      expect(closeButton, findsOneWidget);
      await tester.tap(closeButton);
      await tester.pumpAndSettle();

      expect(find.byType(Pp02SaveExitDialog), findsOneWidget);
      expect(find.text('Leave the claim form?'), findsOneWidget);
      expect(find.text('Save and exit'), findsOneWidget);
      expect(find.text('Keep filling'), findsOneWidget);
      expect(find.text('Discard this draft'), findsOneWidget);

      // Tap Keep filling dismisses dialog
      await tester.tap(find.text('Keep filling'));
      await tester.pumpAndSettle();

      expect(find.byType(Pp02SaveExitDialog), findsNothing);
      expect(find.text('New claim'), findsOneWidget);
    });

    testWidgets(
        'Step 9 renders evidence slots with camera and storage buttons',
        (tester) async {
      final container = ProviderContainer();
      final controller = container
          .read(claimFormControllerProvider('test_step_9').notifier);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('en'),
            home: Pp01ClaimFormSheet(draftId: 'test_step_9'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Jump directly to step 9
      controller.goToStep(9);
      await tester.pumpAndSettle();

      expect(
        find.text('Step 9 of 11 · Saved on this device'),
        findsOneWidget,
      );
      expect(find.text('Plate close-up'), findsOneWidget);
      expect(
        find.text('Scene photos (vehicles and plates visible)'),
        findsOneWidget,
      );
      expect(find.text('Damage to your vehicle'), findsOneWidget);
      expect(find.text('Paper claim form, front'), findsOneWidget);
      expect(find.text('Paper claim form, back (declaration)'), findsOneWidget);
      expect(find.text("The other driver's papers"), findsOneWidget);
      expect(find.text('Camera'), findsWidgets);
      expect(find.text('My Storage'), findsWidgets);
    });

    testWidgets('Step 11 displays review summary rows and legal declaration',
        (tester) async {
      final container = ProviderContainer();
      final controller = container
          .read(claimFormControllerProvider('test_step_11').notifier);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('en'),
            home: Pp01ClaimFormSheet(draftId: 'test_step_11'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Jump directly to step 11
      controller.goToStep(11);
      await tester.pumpAndSettle();

      expect(
        find.text('Step 11 of 11 · Saved on this device'),
        findsOneWidget,
      );
      expect(find.text('Send claim'), findsOneWidget);
      expect(find.text('Summary of answers'), findsOneWidget);
      expect(find.text('Driver signature'), findsOneWidget);
      expect(
        find.text(
          'Statutory deadline: Joint accident reports must be filed '
          'within 7 calendar days of the accident date (Ordinance 95/07).',
        ),
        findsOneWidget,
      );
    });
  });
}
