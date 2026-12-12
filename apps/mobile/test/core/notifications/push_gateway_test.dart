import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/notifications/notification_channels.dart';
import 'package:mobile/core/notifications/push_gateway.dart';

void main() {
  group('NotificationChannels & PushGateway helpers (S7.4)', () {
    test('defines the four required channels and maps types accurately', () {
      expect(
        NotificationChannels.all.map((c) => c.id),
        containsAll(['claims', 'chat', 'tow', 'reminders']),
      );
      expect(
        NotificationChannels.resolveChannelForType('claim_sent'),
        NotificationChannels.claims,
      );
      expect(
        NotificationChannels.resolveChannelForType('status_changed'),
        NotificationChannels.claims,
      );
      expect(
        NotificationChannels.resolveChannelForType('chat_message'),
        NotificationChannels.chat,
      );
      expect(
        NotificationChannels.resolveChannelForType('tow_status'),
        NotificationChannels.tow,
      );
      expect(
        NotificationChannels.resolveChannelForType('subscription_expiring'),
        NotificationChannels.reminders,
      );
      expect(
        NotificationChannels.resolveChannelForType('policy_expiry'),
        NotificationChannels.reminders,
      );
    });

    test('normalizes accitrack:// and relative deep links', () {
      expect(
        normalizeNotificationDeepLink('accitrack://claims/clm_42'),
        '/claims/clm_42',
      );
      expect(
        normalizeNotificationDeepLink('accitrack://claims/clm_42/chat'),
        '/claims/clm_42/chat',
      );
      expect(
        normalizeNotificationDeepLink('/claims/clm_99'),
        '/claims/clm_99',
      );
      expect(normalizeNotificationDeepLink(''), isNull);
    });
  });
}
