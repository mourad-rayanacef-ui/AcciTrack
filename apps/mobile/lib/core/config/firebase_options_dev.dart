import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

final class FirebaseOptionsDev {
  const FirebaseOptionsDev._();

  static const String projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'accitrack-dev',
  );

  static const FirebaseOptions currentPlatform = FirebaseOptions(

    apiKey: 'AIzaSyB12345678901234567890123456789012',
    appId: '1:123456789012:android:abcdef0123456789abcdef',
    messagingSenderId: '123456789012',
    projectId: projectId,
    storageBucket: '$projectId.appspot.com',
  );
}
