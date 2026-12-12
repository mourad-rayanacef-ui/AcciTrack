import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/outbox/outbox_providers.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/auth/presentation/widgets/pp13_session_expired_dialog.dart';
import 'package:mobile/features/security/application/app_lock_providers.dart';
import 'package:mobile/features/settings/application/settings_providers.dart';

class AcciTrackApp extends ConsumerStatefulWidget {
  const AcciTrackApp({super.key});

  @override
  ConsumerState<AcciTrackApp> createState() => _AcciTrackAppState();
}

class _AcciTrackAppState extends ConsumerState<AcciTrackApp>
    with WidgetsBindingObserver {
  StreamSubscription<SessionExpiredEvent>? _sessionExpiredSub;
  StreamSubscription<bool>? _connectivitySub;
  StreamSubscription<String>? _pushDeepLinkSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(outboxWifiOnlyProvider.notifier).state =
          ref.read(uploadOnWifiOnlyProvider);
      unawaited(ref.read(evidenceRetentionServiceProvider).purgeExpired());
      unawaited(ref.read(outboxSchedulerProvider).initialize());
      unawaited(ref.read(outboxWorkerProvider).drain());
      _connectivitySub = ref
          .read(connectivityServiceProvider)
          .onConnectivityChanged
          .listen((online) {
        if (online) {
          unawaited(ref.read(outboxWorkerProvider).drain());
        }
      });
      _sessionExpiredSub =
          ref.read(eventBusProvider).on<SessionExpiredEvent>().listen((_) {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          Pp13SessionExpiredDialog.show(ctx);
        }
      });
      _pushDeepLinkSub =
          ref.read(pushGatewayProvider).onDeepLinkTap.listen((route) {
        ref.read(appRouterProvider).go(route);
      });
      _syncPushGateway();
    });
  }

  void _syncPushGateway() {
    final session = ref.read(sessionProvider);
    final locale = ref.read(localeControllerProvider);
    final gateway = ref.read(pushGatewayProvider);
    if (session.isAuthenticated && session.uid.isNotEmpty) {
      unawaited(
        gateway.start(uid: session.uid, localeCode: locale.languageCode),
      );
    } else {
      unawaited(gateway.stop());
    }
  }

  @override
  void dispose() {
    _pushDeepLinkSub?.cancel();
    _connectivitySub?.cancel();
    _sessionExpiredSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final clock = ref.read(clockProvider);
    final notifier = ref.read(appLockProvider.notifier);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      notifier.onAppBackgrounded(clock.now());
    } else if (state == AppLifecycleState.resumed) {
      final remoteConfig = ref.read(remoteConfigProvider);
      notifier.onAppResumed(
        clock.now(),
        remoteConfig.appLockTimeoutSec,
      );
      unawaited(ref.read(evidenceRetentionServiceProvider).purgeExpired());
      unawaited(ref.read(outboxWorkerProvider).drain());
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(uploadOnWifiOnlyProvider, (_, next) {
      ref.read(outboxWifiOnlyProvider.notifier).state = next;
      unawaited(
        ref
            .read(outboxSchedulerProvider)
            .syncWifiOnlyPreference(wifiOnly: next),
      );
      if (!next) {
        unawaited(ref.read(outboxWorkerProvider).drain());
      }
    });
    ref.listen<AuthSession>(sessionProvider, (_, __) => _syncPushGateway());
    final isProto = const AppEnv().isProto;
    final locale = ref.watch(localeControllerProvider);
    final router = ref.watch(appRouterProvider);

    final child = MaterialApp.router(
      title: 'AcciTrack',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light(locale),
      routerConfig: router,
    );

    if (isProto) {
      return Directionality(
        textDirection: locale.languageCode == 'ar'
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: Banner(
          message: 'PROTO',
          location: BannerLocation.topEnd,
          color: AppColors.blue,
          child: child,
        ),
      );
    }

    return child;
  }
}
