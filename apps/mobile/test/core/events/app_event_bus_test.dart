import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/events/app_event_bus.dart';

final class AuthChangedEvent {
  const AuthChangedEvent(this.userId);
  final String? userId;
}

final class LocaleChangedEvent {
  const LocaleChangedEvent(this.localeCode);
  final String localeCode;
}

void main() {
  group('AppEventBus', () {
    test('dispatches events strictly to matching subscribers', () async {
      final bus = AppEventBus();
      final authEvents = <AuthChangedEvent>[];
      final localeEvents = <LocaleChangedEvent>[];

      final sub1 = bus.on<AuthChangedEvent>().listen(authEvents.add);
      final sub2 = bus.on<LocaleChangedEvent>().listen(localeEvents.add);

      bus.fire(const AuthChangedEvent('user_123'));
      bus.fire(const LocaleChangedEvent('ar'));
      bus.fire(const AuthChangedEvent(null));

      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(authEvents.length, 2);
      expect(authEvents[0].userId, 'user_123');
      expect(authEvents[1].userId, isNull);

      expect(localeEvents.length, 1);
      expect(localeEvents[0].localeCode, 'ar');

      await sub1.cancel();
      await sub2.cancel();
      bus.dispose();
    });
  });
}
