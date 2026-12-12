import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/features/subscription/application/subscription_providers.dart';
import 'package:mobile/features/subscription/domain/entities/subscription_info.dart';
import 'package:mobile/features/subscription/presentation/widgets/entitlement_gate.dart';

void main() {
  Widget createTestWidget({
    required String mode,
    required SubscriptionStatus status,
    required String feature,
    Widget child = const Text('Gated Content Visible'),
  }) {
    final sub = SubscriptionInfo(
      id: 'sub_test',
      planName: 'AcciTrack Driver Pro',
      status: status,
      validFrom: DateTime.now().subtract(const Duration(days: 10)),
    );

    return ProviderScope(
      overrides: [
        remoteConfigProvider.overrideWithValue(
          LocalRemoteConfigService(subscriptionEnforcement: mode),
        ),
        subscriptionProvider.overrideWithValue(sub),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: EntitlementGate(
            feature: feature,
            child: child,
          ),
        ),
      ),
    );
  }

  group('EntitlementGate Widget Tests', () {
    testWidgets('mode off: renders child with no banner regardless of status',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          mode: 'off',
          status: SubscriptionStatus.expired,
          feature: 'claims',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gated Content Visible'), findsOneWidget);
      expect(find.textContaining('Subscription inactive'), findsNothing);
      expect(find.text('Subscription required'), findsNothing);
    });

    testWidgets('mode soft + active status: renders child with no banner',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          mode: 'soft',
          status: SubscriptionStatus.active,
          feature: 'claims',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gated Content Visible'), findsOneWidget);
      expect(find.textContaining('Subscription inactive'), findsNothing);
    });

    testWidgets(
        'mode soft + expired status: renders soft banner and child content',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          mode: 'soft',
          status: SubscriptionStatus.expired,
          feature: 'claims',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gated Content Visible'), findsOneWidget);
      expect(
        find.textContaining('Subscription inactive. Running in grace mode.'),
        findsOneWidget,
      );
      expect(find.text('View subscription'), findsOneWidget);
    });

    testWidgets('mode hard + active status: renders child content',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          mode: 'hard',
          status: SubscriptionStatus.active,
          feature: 'claims',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gated Content Visible'), findsOneWidget);
      expect(find.text('Subscription required'), findsNothing);
    });

    testWidgets('mode hard + expired status: renders locked placeholder',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          mode: 'hard',
          status: SubscriptionStatus.expired,
          feature: 'claims',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gated Content Visible'), findsNothing);
      expect(find.text('Subscription required'), findsOneWidget);
      expect(find.text('View subscription'), findsOneWidget);
    });
  });
}
