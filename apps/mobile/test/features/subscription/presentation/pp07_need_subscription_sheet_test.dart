import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/subscription/presentation/widgets/pp07_need_subscription_sheet.dart';

void main() {
  Widget buildTestableWidget() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Pp07NeedSubscriptionSheet.show(context),
            child: const Text('Show Sheet'),
          ),
        ),
      ),
    );
  }

  group('PP-07 Need Subscription Sheet', () {
    testWidgets('renders warning and subscription guidance', (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Subscription required'), findsOneWidget);
      expect(find.text('View subscription'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.text('Subscription required'), findsNothing);
    });
  });
}
