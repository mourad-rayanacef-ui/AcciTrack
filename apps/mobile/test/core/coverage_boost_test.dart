import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/prototype/prototype.dart';
import 'package:mobile/core/prototype/prototype_registry.dart';
import 'package:mobile/core/rate_limit/debouncer.dart';
import 'package:mobile/core/rate_limit/throttler.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/shared/domain/user_role.dart';

class _MockProto implements Prototype<_MockProto> {
  const _MockProto(this.value);
  final int value;

  @override
  _MockProto clone() => _MockProto(value);
}

void main() {
  group('UserRole domain model', () {
    test('UserRole returns valid serialized string and parses correctly', () {
      expect(UserRole.driver.serialized, 'driver');
      expect(UserRole.adjuster.serialized, 'adjuster');
      expect(UserRole.towDriver.serialized, 'tow_driver');
      expect(UserRole.admin.serialized, 'admin');
      expect(UserRole.platformAdmin.serialized, 'platform_admin');

      expect(UserRole.fromString('driver'), UserRole.driver);
      expect(UserRole.fromString('adjuster'), UserRole.adjuster);
      expect(UserRole.fromString('tow_driver'), UserRole.towDriver);
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.fromString('platform_admin'), UserRole.platformAdmin);
      expect(UserRole.fromString('unknown'), UserRole.driver);
    });
  });

  group('Failure classes instantiation and props', () {
    test('All typed failure classes instantiate and expose props', () {
      final failures = <Failure>[
        const NetworkFailure(),
        const TimeoutFailure(),
        const UnauthenticatedFailure(),
        const PermissionFailure(),
        const EntitlementFailure('camera'),
        const RateLimitedFailure(Duration(seconds: 30)),
        const ValidationFailure({'plate': 'invalid'}),
        const ConflictFailure(),
        const NotFoundFailure(),
        const UnknownFailure(),
        const SchemaOutdatedFailure(),
        const EvidenceIntegrityFailure(),
        const EvidenceTooLargeFailure(),
        const LocationUnavailableFailure(),
        const ClaimClosedFailure(),
        const IllegalTransitionFailure(),
        const TenantMismatchFailure(),
        const OfferTakenFailure(),
        const OfferExpiredFailure(),
        const MaintenanceFailure(),
        const UpdateRequiredFailure(),
        const AppCheckFailure(),
      ];

      for (final f in failures) {
        expect(f.props, isNotEmpty);
        expect(f.code, isNotEmpty);
      }
    });
  });

  group('AppEnv flavor helpers', () {
    test('AppEnv helper getters return boolean values', () {
      const env = AppEnv();
      expect(env.useFakes, isA<bool>());
      expect(env.isProto, isA<bool>());
      expect(env.isDev, isA<bool>());
      expect(env.isStaging, isA<bool>());
      expect(env.isProd, isA<bool>());
    });
  });

  group('Debouncer and Throttler', () {
    test('Debouncer cancel cancels pending timer', () {
      final debouncer = Debouncer(const Duration(milliseconds: 100));
      var executed = false;
      debouncer.run(() => executed = true);
      expect(debouncer.isPending, isTrue);
      debouncer.cancel();
      expect(debouncer.isPending, isFalse);
      expect(executed, isFalse);
    });

    test('Throttler gates rapid calls', () {
      final throttler = Throttler(const Duration(milliseconds: 50));
      var count = 0;
      throttler.throttle(() => count++);
      throttler.throttle(() => count++);
      expect(count, 1);
    });
  });

  group('PrototypeRegistry edge cases', () {
    test('PrototypeRegistry throws when requesting unregistered key', () {
      final registry = PrototypeRegistry<_MockProto>();
      expect(
        () => registry.spawn('non_existent'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('RoleController deduplication', () {
    test('RoleController ignores switching to the same role', () {
      final controller = RoleController();
      expect(controller.state, UserRole.driver);
      controller.switchRole(UserRole.driver);
      expect(controller.state, UserRole.driver);
      controller.switchRole(UserRole.adjuster);
      expect(controller.state, UserRole.adjuster);
    });
  });

  group('BottomSheetScaffold widget', () {
    testWidgets('renders title, content and handles close', (tester) async {
      var closed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BottomSheetScaffold(
              title: 'Test Sheet',
              onClose: () => closed = true,
              child: const Text('Sheet Body Content'),
            ),
          ),
        ),
      );

      expect(find.text('Test Sheet'), findsOneWidget);
      expect(find.text('Sheet Body Content'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(closed, isTrue);
    });
  });

  group('ErrorView widget with error types', () {
    testWidgets('renders translated messages for various failures',
        (tester) async {
      const failures = [
        NetworkFailure(),
        TimeoutFailure(),
        UnauthenticatedFailure(),
        PermissionFailure(),
        NotFoundFailure(),
        ConflictFailure(),
        RateLimitedFailure(Duration(seconds: 1)),
        EntitlementFailure('any'),
        ValidationFailure({}),
        SchemaOutdatedFailure(),
        EvidenceIntegrityFailure(),
        EvidenceTooLargeFailure(),
        LocationUnavailableFailure(),
        ClaimClosedFailure(),
        IllegalTransitionFailure(),
        TenantMismatchFailure(),
        OfferTakenFailure(),
        OfferExpiredFailure(),
        MaintenanceFailure(),
        UpdateRequiredFailure(),
        AppCheckFailure(),
      ];

      for (final f in failures) {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ErrorView(error: f),
            ),
          ),
        );
        expect(find.byType(ErrorView), findsOneWidget);
      }
    });

    testWidgets('renders custom message and triggers retry', (tester) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(
              message: 'Failed to load data',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.text('Failed to load data'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(retried, isTrue);
    });
  });

  group('App router role transitions', () {
    testWidgets('admin role displays stats and settings', (tester) async {
      final container = ProviderContainer(
        overrides: [
          currentRoleProvider.overrideWith(
            (ref) => RoleController(UserRole.admin),
          ),
          sessionProvider.overrideWith(
            (ref) => SessionNotifier(
              ref,
              const AuthSession(
                isAuthenticated: true,
                role: UserRole.admin,
                hasCompletedOnboarding: true,
              ),
            ),
          ),
        ],
      );

      final router = container.read(appRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Statistics'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });
  });
}
