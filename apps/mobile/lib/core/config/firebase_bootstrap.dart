import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/config/firebase_options_dev.dart';
import 'package:mobile/core/logging/crash_reporter.dart';
import 'package:mobile/core/notifications/push_gateway.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/core/remote_config/remote_config_service.dart';

final class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({
    required this.crashReporter,
    required this.remoteConfigService,
  });

  final CrashReporter crashReporter;
  final RemoteConfigService remoteConfigService;
}

Future<FirebaseBootstrapResult> initFirebaseForFlavor(String flavor) async {
  if (flavor == 'proto') {
    return const FirebaseBootstrapResult(
      crashReporter: NoopCrashReporter(),
      remoteConfigService: LocalRemoteConfigService(),
    );
  }

  final hasEmulator = AppEnv.emulatorHost.isNotEmpty;
  if (!AppEnv.useFirebaseEnv && !hasEmulator) {
    return const FirebaseBootstrapResult(
      crashReporter: NoopCrashReporter(),
      remoteConfigService: LocalRemoteConfigService(),
    );
  }

  if (flavor == 'dev') {
    await Firebase.initializeApp(
      options: FirebaseOptionsDev.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(accitrackFcmBackgroundHandler);

    if (hasEmulator) {
      const emulatorHost = AppEnv.emulatorHost;
      await FirebaseAuth.instance.useAuthEmulator(
        emulatorHost,
        9099,
        automaticHostMapping: false,
      );
      await FirebaseAuth.instance.setSettings(
        appVerificationDisabledForTesting: true,
        forceRecaptchaFlow: false,
      );
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: 50 * 1024 * 1024,
      );
      FirebaseFirestore.instance.useFirestoreEmulator(
        emulatorHost,
        8085,
        automaticHostMapping: false,
      );
      FirebaseFunctions.instanceFor(region: 'africa-south1')
          .useFunctionsEmulator(
        emulatorHost,
        5001,
        automaticHostMapping: false,
      );
      await FirebaseStorage.instance.useStorageEmulator(
        emulatorHost,
        9199,
        automaticHostMapping: false,
      );
    }

    return const FirebaseBootstrapResult(
      crashReporter: NoopCrashReporter(),
      remoteConfigService: LocalRemoteConfigService(),
    );
  }

  return const FirebaseBootstrapResult(
    crashReporter: NoopCrashReporter(),
    remoteConfigService: LocalRemoteConfigService(),
  );
}
