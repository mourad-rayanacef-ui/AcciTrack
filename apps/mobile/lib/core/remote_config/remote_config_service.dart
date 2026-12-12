abstract interface class RemoteConfigService {
  bool get maintenanceMode;
  int get minVersion;
  int get appLockTimeoutSec;
  int get privacyVersion;
  String get subscriptionEnforcement;
  int get storageRetentionDays;
  String get claimDeclarationText;
  Map<String, String> get emergencyNumbers;
  List<String> get emergencyChecklist;

  String getString(String key);
  bool getBool(String key);
  int getInt(String key);
  double getDouble(String key);

  Future<void> fetchAndActivate();
}
