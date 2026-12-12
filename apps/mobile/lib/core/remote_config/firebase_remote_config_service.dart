import 'dart:convert';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:mobile/core/remote_config/remote_config_service.dart';

class FirebaseRemoteConfigService implements RemoteConfigService {
  FirebaseRemoteConfigService(this._remoteConfig);

  final FirebaseRemoteConfig _remoteConfig;

  static Future<FirebaseRemoteConfigService> create() async {
    final rc = FirebaseRemoteConfig.instance;
    await rc.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(hours: 1),
      ),
    );
    await rc.setDefaults({
      'maintenance_mode': false,
      'min_version': 1,
      'app_lock_timeout_sec': 60,
      'privacy_version': 1,
      'subscription_enforcement': 'soft',
      'storage_retention_days': 30,
      'claim_declaration_text':
          '[PLACEHOLDER] I declare on my honour that the information given '
              'above is true and complete (Ord. 95/07).',
      'emergency_numbers': jsonEncode({
        'police': '17',
        'gendarmerie': '1055',
        'civil_protection': '14',
        'ambulance': '115',
      }),
      'emergency_checklist': jsonEncode([
        'Stop safely and turn on hazard lights',
        'Check for injuries and call emergency services if needed',
        'Take photos of the scene and both vehicle plates',
        'Fill and sign the constat amiable with the other driver',
        'Submit your claim or scene photos before moving vehicles',
      ]),
    });
    return FirebaseRemoteConfigService(rc);
  }

  @override
  bool get maintenanceMode => _remoteConfig.getBool('maintenance_mode');

  @override
  int get minVersion => _remoteConfig.getInt('min_version');

  @override
  int get appLockTimeoutSec => _remoteConfig.getInt('app_lock_timeout_sec');

  @override
  int get privacyVersion => _remoteConfig.getInt('privacy_version');

  @override
  String get subscriptionEnforcement =>
      _remoteConfig.getString('subscription_enforcement');

  @override
  int get storageRetentionDays {
    final val = _remoteConfig.getInt('storage_retention_days');
    return val > 0 ? val : 30;
  }

  @override
  String get claimDeclarationText {
    final val = _remoteConfig.getString('claim_declaration_text');
    return val.trim().isNotEmpty
        ? val
        : '[PLACEHOLDER] I declare on my honour that the information given '
            'above is true and complete (Ord. 95/07).';
  }

  @override
  Map<String, String> get emergencyNumbers {
    try {
      final raw = _remoteConfig.getString('emergency_numbers');
      if (raw.isEmpty) {
        return const {
          'police': '17',
          'gendarmerie': '1055',
          'civil_protection': '14',
          'ambulance': '115',
        };
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return const {
        'police': '17',
        'gendarmerie': '1055',
        'civil_protection': '14',
        'ambulance': '115',
      };
    }
  }

  @override
  List<String> get emergencyChecklist {
    try {
      final raw = _remoteConfig.getString('emergency_checklist');
      if (raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => e.toString()).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  String getString(String key) => _remoteConfig.getString(key);

  @override
  bool getBool(String key) => _remoteConfig.getBool(key);

  @override
  int getInt(String key) => _remoteConfig.getInt(key);

  @override
  double getDouble(String key) => _remoteConfig.getDouble(key);

  @override
  Future<void> fetchAndActivate() async {
    try {
      await _remoteConfig.fetchAndActivate();
    } catch (_) {

    }
  }
}
