import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/presentation/widgets/pp05_send_result_dialog.dart';

void main() {
  Widget buildTestableWidget({required bool isQueuedOffline}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Pp05SendResultDialog.show(
              context,
              claimNumber: 'CLM-2026-TEST',
              isQueuedOffline: isQueuedOffline,
            ),
            child: const Text('Show Dialog'),
          ),
        ),
      ),
    );
  }

  group('PP-05 Send Result Dialog', () {
    testWidgets('renders sent successfully dialog', (tester) async {
      await tester.pumpWidget(buildTestableWidget(isQueuedOffline: false));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Claim submitted!'), findsOneWidget);
      expect(find.textContaining('CLM-2026-TEST'), findsOneWidget);
      expect(find.text('View My Claims'), findsOneWidget);
    });

    testWidgets('renders queued offline dialog', (tester) async {
      await tester.pumpWidget(buildTestableWidget(isQueuedOffline: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Claim queued offline'), findsOneWidget);
      expect(find.text('View My Claims'), findsOneWidget);
    });
  });
}
