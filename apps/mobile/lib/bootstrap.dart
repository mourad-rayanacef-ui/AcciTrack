import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/config/firebase_bootstrap.dart';
import 'package:mobile/core/logging/crash_reporter.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/core/remote_config/remote_config_service.dart';

final crashReporterProvider = Provider<CrashReporter>((ref) {
  return const NoopCrashReporter();
});

final remoteConfigProvider = Provider<RemoteConfigService>((ref) {
  return const LocalRemoteConfigService();
});

Future<void> bootstrap(
  FutureOr<Widget> Function() builder, {
  String? flavor,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  final activeFlavor = flavor ?? AppEnv.flavor;
  AppEnv.activeFlavor = activeFlavor;

  final firebaseResult = await initFirebaseForFlavor(activeFlavor);
  final crashReporter = firebaseResult.crashReporter;

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    crashReporter.recordError(
      details.exception,
      details.stack,
      reason: details.context,
      fatal: true,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    crashReporter.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(
    ProviderScope(
      overrides: [
        crashReporterProvider.overrideWithValue(crashReporter),
        remoteConfigProvider
            .overrideWithValue(firebaseResult.remoteConfigService),
      ],
      child: await builder(),
    ),
  );
}
