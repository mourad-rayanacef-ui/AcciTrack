import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';

void main() {
  group('ConnectivityService Tests', () {
    test('FakeConnectivityService reports initial connection state', () async {
      final service = FakeConnectivityService();
      expect(service.isConnected, isTrue);
      expect(await service.checkConnected(), isTrue);
      service.dispose();
    });

    test('FakeConnectivityService emits stream updates on change', () async {
      final service = FakeConnectivityService();
      final events = <bool>[];
      final subscription = service.onConnectivityChanged.listen(events.add);

      service.setConnected(connected: false);
      service.setConnected(connected: false); // duplicate ignored
      service.setConnected(connected: true);

      await Future<void>.delayed(Duration.zero);

      expect(events, equals([false, true]));
      expect(service.isConnected, isTrue);

      await subscription.cancel();
      service.dispose();
    });
  });
}
