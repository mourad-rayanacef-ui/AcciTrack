import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';

void main() {
  group('LocalRemoteConfigService', () {
    late LocalRemoteConfigService service;

    setUp(() {
      service = const LocalRemoteConfigService();
    });

    test('exposes expected typed default values', () {
      expect(service.maintenanceMode, isFalse);
      expect(service.minVersion, equals(1));
      expect(service.appLockTimeoutSec, equals(60));
      expect(service.privacyVersion, equals(1));
      expect(service.subscriptionEnforcement, equals('soft'));
    });

    test('exposes Algerian emergency numbers by default', () {
      expect(service.emergencyNumbers['police'], equals('17'));
      expect(service.emergencyNumbers['gendarmerie'], equals('1055'));
      expect(service.emergencyNumbers['civil_protection'], equals('14'));
      expect(service.emergencyNumbers['ambulance'], equals('115'));
    });

    test('emergency checklist has 5 essential steps', () {
      expect(service.emergencyChecklist.length, equals(5));
      expect(service.emergencyChecklist.first, contains('hazard lights'));
    });

    test('generic typed getters return matching values', () {
      expect(service.getBool('maintenance_mode'), isFalse);
      expect(service.getInt('min_version'), equals(1));
      expect(service.getInt('app_lock_timeout_sec'), equals(60));
      expect(service.getString('subscription_enforcement'), equals('soft'));
      expect(service.getDouble('unknown'), equals(0.0));
    });

    test('fetchAndActivate completes without error offline', () async {
      await expectLater(service.fetchAndActivate(), completes);
    });
  });
}
