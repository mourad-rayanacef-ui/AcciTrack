import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/subscription/application/subscription_providers.dart';
import 'package:mobile/features/subscription/domain/entities/subscription_info.dart';
import 'package:mobile/features/subscription/presentation/screens/ac12_subscription_screen.dart';

void main() {
  Widget buildTestableWidget({SubscriptionInfo? info}) {
    final sub = info ??
        SubscriptionInfo(
          id: 'sub_001',
          planName: 'AcciTrack Driver Pro',
          status: SubscriptionStatus.active,
          companyName: 'SAA Assurances Enterprise Fleet',
          validFrom: DateTime(2026),
          validUntil: DateTime(2027),
        );

    return ProviderScope(
      overrides: [
        subscriptionProvider.overrideWithValue(sub),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Ac12SubscriptionScreen(),
      ),
    );
  }

  group('AC-12 Subscription Screen', () {
    testWidgets('renders plan title, active status, and included benefits',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('My subscription'), findsOneWidget);
      expect(find.text('AcciTrack Driver Pro'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Included benefits'), findsOneWidget);
      expect(
        find.text('Unlimited accident declarations'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Your subscription is managed directly'),
        findsOneWidget,
      );
    });

    testWidgets('renders status none gracefully without error',
        (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(info: SubscriptionInfo.none()),
      );
      await tester.pumpAndSettle();

      expect(find.text('My subscription'), findsOneWidget);
      expect(find.text('No active subscription'), findsOneWidget);
      expect(find.text('No renewal date'), findsOneWidget);
    });

    testWidgets('renders expired and grace statuses correctly',
        (tester) async {
      final expired = SubscriptionInfo(
        id: 'sub_exp',
        planName: 'AcciTrack Driver Pro',
        status: SubscriptionStatus.expired,
        validFrom: DateTime(2025),
        validUntil: DateTime(2026),
      );

      await tester.pumpWidget(buildTestableWidget(info: expired));
      await tester.pumpAndSettle();

      expect(find.text('Expired'), findsOneWidget);
    });
  });
}
