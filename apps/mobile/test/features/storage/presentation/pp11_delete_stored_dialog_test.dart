import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/storage/presentation/widgets/pp11_delete_stored_dialog.dart';

Widget _buildDialogApp({
  required VoidCallback onConfirm,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => Pp11DeleteStoredDialog.show(
            context,
            onConfirm: onConfirm,
          ),
          child: const Text('Open Dialog'),
        ),
      ),
    ),
  );
}

void main() {
  group('PP-11 Delete Stored Photo Dialog', () {
    testWidgets('renders confirmation title, subtitle, and action buttons',
        (tester) async {
      await tester.pumpWidget(_buildDialogApp(onConfirm: () {}));
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this photo?'), findsOneWidget);
      expect(
        find.textContaining('It will be removed from My storage for good'),
        findsOneWidget,
      );
      expect(find.text('Delete photo'), findsOneWidget);
      expect(find.text('Keep it'), findsOneWidget);
    });

    testWidgets('tapping Delete photo triggers onConfirm callback',
        (tester) async {
      var confirmed = false;
      await tester.pumpWidget(
        _buildDialogApp(onConfirm: () => confirmed = true),
      );
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete photo'));
      await tester.pumpAndSettle();

      expect(confirmed, isTrue);
      expect(find.text('Delete this photo?'), findsNothing);
    });

    testWidgets('renders warning when photo is used in a claim',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Pp11DeleteStoredDialog(
              onConfirm: () {},
              isUsed: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('attached to a draft or claim'),
        findsOneWidget,
      );
    });

    testWidgets('tapping Keep it closes dialog without onConfirm',
        (tester) async {
      var confirmed = false;
      await tester.pumpWidget(
        _buildDialogApp(onConfirm: () => confirmed = true),
      );
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();

      expect(confirmed, isFalse);
      expect(find.text('Delete this photo?'), findsNothing);
    });
  });
}
