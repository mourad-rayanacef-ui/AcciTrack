import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/tow_request/presentation/widgets/pp17_tow_cancel_dialog.dart';

void main() {
  Widget buildTestableWidget() {
    return const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('en'),
      home: Scaffold(
        body: Pp17TowCancelDialog(),
      ),
    );
  }

  group('PP-17 Tow Cancel Dialog', () {
    testWidgets('renders title, warning message, and choice buttons',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Cancel the tow?'), findsOneWidget);
      expect(
        find.textContaining('Karim B. is already on the way'),
        findsOneWidget,
      );
      expect(find.text('Cancel the tow'), findsOneWidget);
      expect(find.text('Keep the tow'), findsOneWidget);
    });
  });
}
