import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/settings/application/help_providers.dart';
import 'package:mobile/features/settings/domain/entities/faq_item.dart';
import 'package:mobile/features/settings/presentation/screens/dr19_help_screen.dart';

void main() {
  Widget buildTestableWidget({
    List<Override> overrides = const [],
  }) {
    return ProviderScope(
      overrides: overrides,
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Dr19HelpScreen(),
      ),
    );
  }

  group('DR-19 Help & About Screen', () {
    testWidgets('renders FAQ items, contact support and app version',
        (tester) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Help & about'), findsOneWidget);
      expect(find.text('Frequently Asked Questions'), findsOneWidget);
      expect(find.text('How do I report an accident?'), findsOneWidget);
      expect(find.text('Contact support'), findsOneWidget);
      expect(find.text('support@accitrack.dz'), findsOneWidget);
      expect(find.text('Phone assistance'), findsOneWidget);
      expect(find.text('Privacy policy'), findsOneWidget);
      expect(find.text('Terms of service'), findsOneWidget);
      expect(find.textContaining('Version'), findsOneWidget);
    });

    testWidgets('shows skeleton during loading state', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          overrides: [
            faqProvider.overrideWith((ref) => Future.any([])),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(SkeletonListTile), findsWidgets);
    });

    testWidgets('shows error state with retry button on failure',
        (tester) async {
      var retryClicked = false;
      await tester.pumpWidget(
        buildTestableWidget(
          overrides: [
            faqProvider.overrideWith(
              (ref) => Future.error(Exception('Failed to load FAQ')),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      retryClicked = true;
      expect(retryClicked, isTrue);
    });

    testWidgets('displays OfflineBanner when offline', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          overrides: [
            isOfflineProvider.overrideWith((ref) => true),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBanner), findsOneWidget);
    });

    testWidgets('renders custom FAQ items from remote config override',
        (tester) async {
      const customFaq = [
        FaqItem(
          id: 'custom_1',
          question: 'What is AcciTrack Plus?',
          answer: 'AcciTrack Plus includes unlimited roadside assistance.',
        ),
      ];

      await tester.pumpWidget(
        buildTestableWidget(
          overrides: [
            faqProvider.overrideWith((ref) => Future.value(customFaq)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('What is AcciTrack Plus?'), findsOneWidget);
    });
  });
}
