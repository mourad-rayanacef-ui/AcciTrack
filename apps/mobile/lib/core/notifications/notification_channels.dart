import 'package:flutter_local_notifications/flutter_local_notifications.dart';

abstract final class NotificationChannels {
  static const String claims = 'claims';
  static const String chat = 'chat';
  static const String tow = 'tow';
  static const String reminders = 'reminders';

  static const List<AndroidNotificationChannel> all = [
    AndroidNotificationChannel(
      claims,
      'Claims updates',
      description: 'Claim status updates, info requests, and decisions.',
      importance: Importance.high,
    ),
    AndroidNotificationChannel(
      chat,
      'Adjuster chat',
      description: 'Direct messages with your claims adjuster.',
      importance: Importance.high,
    ),
    AndroidNotificationChannel(
      tow,
      'Roadside towing',
      description: 'Tow truck dispatch and arrival updates.',
      importance: Importance.high,
    ),
    AndroidNotificationChannel(
      reminders,
      'Reminders',
      description: 'Declaration deadlines, subscription, and policy reminders.',
    ),
  ];

  static String resolveChannelForType(String type) {
    return switch (type) {
      'chat_message' => chat,
      'tow_offer' || 'tow_status' || 'tow_completed' => tow,
      'subscription_expiring' ||
      'subscription_expiry' ||
      'policy_expiry' ||
      'deadline_reminder' ||
      'visit_reminder' =>
        reminders,
      _ => claims,
    };
  }

  static Future<void> registerAll(
    FlutterLocalNotificationsPlugin plugin,
  ) async {
    final android = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;
    for (final channel in all) {
      await android.createNotificationChannel(channel);
    }
  }
}
