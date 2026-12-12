import 'package:flutter_riverpod/flutter_riverpod.dart';

final class AppEnv {
  const AppEnv([this._overrideFlavor]);

  final String? _overrideFlavor;

  static String activeFlavor =
      const String.fromEnvironment('FLAVOR', defaultValue: 'proto');

  static String get flavor => activeFlavor;

  static const firebaseProjectId =
      String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const functionsRegion =
      String.fromEnvironment('FUNCTIONS_REGION', defaultValue: 'africa-south1');
  static const tileUrl = String.fromEnvironment('TILE_URL_TEMPLATE');
  static const emulatorHost = String.fromEnvironment('EMULATOR_HOST');
  static const useFirebaseEnv = bool.fromEnvironment('USE_FIREBASE');

  String get currentFlavor => _overrideFlavor ?? activeFlavor;

  bool get isProto => currentFlavor == 'proto';
  bool get isDev => currentFlavor == 'dev';
  bool get isStaging => currentFlavor == 'staging';
  bool get isProd => currentFlavor == 'prod';

  bool get useDeviceFeatures => !isProto;

  bool get useFirebaseBackend =>
      !isProto && (useFirebaseEnv || emulatorHost.isNotEmpty);

  bool get useFakes => !useFirebaseBackend;
}

final appEnvProvider = Provider<AppEnv>((ref) => const AppEnv());
