import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/presentation/screens/dr10_claim_chat_screen.dart';

void main() {
  Widget buildTestableWidget({String claimId = 'clm_01'}) {
    return ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Dr10ClaimChatScreen(claimId: claimId),
      ),
    );
  }

  group('DR-10 Claim Chat Screen', () {
    testWidgets('renders message list and optimistic sending', (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Claim chat'), findsOneWidget);
      expect(find.text('Karim Mansouri · Claims Adjuster'), findsOneWidget);

      // Verify existing fake message
      expect(find.textContaining('Hello'), findsWidgets);

      // Type new message
      final inputFinder = find.byType(TextField);
      expect(inputFinder, findsOneWidget);

      await tester.enterText(inputFinder, 'I uploaded the paper report');
      await tester.pump();

      // Tap send icon button
      final sendFinder = find.byIcon(Icons.send);
      expect(sendFinder, findsOneWidget);
      await tester.tap(sendFinder);
      await tester.pump();

      // Optimistic message should be present immediately
      expect(find.text('I uploaded the paper report'), findsOneWidget);

      // Advance clock so the simulated 300ms roundtrip finishes cleanly
      await tester.pump(const Duration(milliseconds: 350));
    });
  });
}
