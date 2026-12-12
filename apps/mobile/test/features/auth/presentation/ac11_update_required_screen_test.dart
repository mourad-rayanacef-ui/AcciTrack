import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/auth/presentation/screens/ac11_update_required_screen.dart';

void main() {
  Widget buildTestWidget({
    bool isMaintenance = false,
    String? queryReason,
  }) {
    final path = queryReason != null
        ? '/blocked?reason=$queryReason'
        : '/blocked';
    final router = GoRouter(
      initialLocation: path,
      routes: [
        GoRoute(
          path: '/blocked',
          builder: (context, state) => Ac11UpdateRequiredScreen(
            isMaintenance: isMaintenance,
          ),
        ),
        GoRoute(
          path: '/emergency',
          builder: (context, state) =>
              const Scaffold(body: Text('Emergency Help Screen')),
        ),
      ],
    );

    return MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }

  group('Ac11UpdateRequiredScreen', () {
    testWidgets('renders update required variant with emergency button',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Ac11UpdateRequiredScreen), findsOneWidget);
      expect(find.text('Update Required'), findsOneWidget);
      expect(
        find.textContaining('A newer version of AcciTrack is required'),
        findsOneWidget,
      );
      expect(find.text('Update AcciTrack'), findsOneWidget);
      expect(find.text('Emergency help'), findsOneWidget);
    });

    testWidgets('renders maintenance variant with contact support',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(queryReason: 'maintenance'),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Ac11UpdateRequiredScreen), findsOneWidget);
      expect(find.text('Scheduled Maintenance'), findsOneWidget);
      expect(
        find.textContaining('undergoing scheduled maintenance'),
        findsOneWidget,
      );
      expect(find.text('Contact Support'), findsOneWidget);
      expect(find.text('Emergency help'), findsOneWidget);
    });

    testWidgets('tapping emergency button navigates to /emergency',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(queryReason: 'maintenance'),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(AppButton, 'Emergency help'));
      await tester.pumpAndSettle();

      expect(find.text('Emergency Help Screen'), findsOneWidget);
    });
  });
}
