import 'package:mobile/core/remote_config/remote_config_service.dart';

class LocalRemoteConfigService implements RemoteConfigService {
  const LocalRemoteConfigService({
    this.maintenanceMode = false,
    this.minVersion = 1,
    this.appLockTimeoutSec = 60,
    this.privacyVersion = 1,
    this.subscriptionEnforcement = 'soft',
    this.storageRetentionDays = 30,
    this.claimDeclarationText =
        '[PLACEHOLDER] I declare on my honour that the information given '
            'above is true and complete (Ord. 95/07).',
    this.emergencyNumbers = const {
      'police': '17',
      'gendarmerie': '1055',
      'civil_protection': '14',
      'ambulance': '115',
    },
    this.emergencyChecklist = const [
      'Stop safely and turn on hazard lights',
      'Check for injuries and call emergency services if needed',
      'Take photos of the scene and both vehicle plates',
      'Fill and sign the constat amiable with the other driver',
      'Submit your claim or scene photos before moving vehicles',
    ],
  });

  @override
  final bool maintenanceMode;

  @override
  final int minVersion;

  @override
  final int appLockTimeoutSec;

  @override
  final int privacyVersion;

  @override
  final String subscriptionEnforcement;

  @override
  final int storageRetentionDays;

  @override
  final String claimDeclarationText;

  @override
  final Map<String, String> emergencyNumbers;

  @override
  final List<String> emergencyChecklist;

  @override
  String getString(String key) => switch (key) {
        'subscription_enforcement' => subscriptionEnforcement,
        'claim_declaration_text' => claimDeclarationText,
        _ => '',
      };

  @override
  bool getBool(String key) => switch (key) {
        'maintenance_mode' => maintenanceMode,
        _ => false,
      };

  @override
  int getInt(String key) => switch (key) {
        'min_version' => minVersion,
        'app_lock_timeout_sec' => appLockTimeoutSec,
        'privacy_version' => privacyVersion,
        'storage_retention_days' => storageRetentionDays,
        _ => 0,
      };

  @override
  double getDouble(String key) => 0;

  @override
  Future<void> fetchAndActivate() async {

  }
}
