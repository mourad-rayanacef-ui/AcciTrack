import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/presentation/screens/dr08_info_request_screen.dart';

void main() {
  Widget buildTestableWidget({String claimId = 'clm_01'}) {
    final router = GoRouter(
      initialLocation: '/claims/$claimId/info',
      routes: [
        GoRoute(
          path: '/claims/:id/info',
          builder: (context, state) => Dr08InfoRequestScreen(claimId: claimId),
        ),
      ],
    );

    return ProviderScope(
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    );
  }

  group('DR-08 Information Request Screen', () {
    testWidgets('renders request message, input and submits reply',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Information request'), findsOneWidget);
      expect(find.text("Adjuster's request"), findsOneWidget);
      expect(find.text('Your response'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).first,
        'Here is the requested clarification about the damage.',
      );
      await tester.pump();

      final sendButton = find.text('Send response');
      expect(sendButton, findsOneWidget);

      await tester.tap(sendButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
