import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

enum DeadlineReminderOffset {
  minus48h(Duration(hours: 48), 0),
  minus24h(Duration(hours: 24), 1),
  atDeadline(Duration.zero, 2);

  const DeadlineReminderOffset(this.beforeDeadline, this.slotIndex);

  final Duration beforeDeadline;
  final int slotIndex;
}

class ScheduledDeadlineReminder {
  const ScheduledDeadlineReminder({
    required this.id,
    required this.targetId,
    required this.offset,
    required this.scheduledAt,
    required this.title,
    required this.body,
    this.payload,
  });

  final int id;
  final String targetId;
  final DeadlineReminderOffset offset;
  final tz.TZDateTime scheduledAt;
  final String title;
  final String body;
  final String? payload;
}

abstract interface class LocalNotificationBackend {
  Future<void> initialize();

  Future<bool> areNotificationsEnabled();

  Future<bool> requestNotificationsPermission();

  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    required String title,
    required String body,
    String? payload,
  });

  Future<void> cancel(int id);
}

class FlutterLocalNotificationBackend implements LocalNotificationBackend {
  FlutterLocalNotificationBackend({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    return await android.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestNotificationsPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    return await android.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    required String title,
    required String body,
    String? payload,
  }) async {
    await initialize();
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: title,
      body: body,
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await initialize();
    await _plugin.cancel(id: id);
  }
}

abstract interface class DeadlineNotificationService {
  Future<void> scheduleForTarget({
    required String targetId,
    required DateTime deadlineAt,
    String localeCode = 'fr',
    String? deepLinkRoute,
  });

  Future<void> cancelForTarget(String targetId);

  Future<bool> hasPermission();

  Future<bool> requestPermission();
}

abstract final class DeadlineNotificationHelper {
  static const String timeZoneName = 'Africa/Algiers';
  static bool _tzInitialized = false;

  static tz.Location ensureAlgiersLocation() {
    if (!_tzInitialized) {
      tzdata.initializeTimeZones();
      _tzInitialized = true;
    }
    final loc = tz.getLocation(timeZoneName);
    tz.setLocalLocation(loc);
    return loc;
  }

  static int notificationId(String targetId, DeadlineReminderOffset offset) {
    var hash = 0;
    for (final unit in targetId.codeUnits) {
      hash = ((hash * 31) + unit) & 0x0FFFFFFF;
    }
    return (hash * 3) + offset.slotIndex + 1;
  }

  static List<ScheduledDeadlineReminder> buildFutureReminders({
    required String targetId,
    required DateTime deadlineAt,
    required DateTime now,
    String localeCode = 'fr',
    String? payload,
  }) {
    final loc = ensureAlgiersLocation();
    final nowUtc = now.toUtc();
    final deadlineUtc = deadlineAt.toUtc();
    final reminders = <ScheduledDeadlineReminder>[];

    for (final offset in DeadlineReminderOffset.values) {
      final fireUtc = deadlineUtc.subtract(offset.beforeDeadline);
      if (!fireUtc.isAfter(nowUtc)) continue;

      final scheduledAt = tz.TZDateTime.from(fireUtc, loc);
      final (title, body) = _localizedCopy(
        localeCode: localeCode,
        offset: offset,
      );
      reminders.add(
        ScheduledDeadlineReminder(
          id: notificationId(targetId, offset),
          targetId: targetId,
          offset: offset,
          scheduledAt: scheduledAt,
          title: title,
          body: body,
          payload: payload,
        ),
      );
    }

    return reminders;
  }

  static (String, String) _localizedCopy({
    required String localeCode,
    required DeadlineReminderOffset offset,
  }) {
    final lang = localeCode.toLowerCase();
    return switch ((lang, offset)) {
      ('ar', DeadlineReminderOffset.minus48h) => (
          'تذكير بموعد التصريح',
          'بقي 48 ساعة لإرسال تصريح الحادث الخاص بك.',
        ),
      ('ar', DeadlineReminderOffset.minus24h) => (
          'تذكير عاجل بموعد التصريح',
          'بقي 24 ساعة لإرسال تصريح الحادث قبل انتهاء المهلة.',
        ),
      ('ar', DeadlineReminderOffset.atDeadline) => (
          'اليوم الأخير للتصريح بالحادث',
          'تنتهي مهلة التصريح القانوني اليوم. أكمل وأرسل ملفك الآن.',
        ),
      ('en', DeadlineReminderOffset.minus48h) => (
          'Declaration deadline approaching',
          '48 hours left to submit your accident claim.',
        ),
      ('en', DeadlineReminderOffset.minus24h) => (
          '24 hours left to declare',
          'Only 24 hours remain before your declaration deadline expires.',
        ),
      ('en', DeadlineReminderOffset.atDeadline) => (
          'Declaration deadline reached',
          'Your legal accident declaration deadline ends now. Submit today.',
        ),
      (_, DeadlineReminderOffset.minus48h) => (
          'Délai de déclaration proche',
          'Il reste 48 heures pour envoyer votre déclaration d’accident.',
        ),
      (_, DeadlineReminderOffset.minus24h) => (
          'Plus que 24 heures pour déclarer',
          'Votre délai légal de déclaration expire dans 24 heures.',
        ),
      (_, DeadlineReminderOffset.atDeadline) => (
          'Dernier jour pour déclarer',
          'Votre délai légal de déclaration expire aujourd’hui.',
        ),
    };
  }
}

class LocalDeadlineNotificationService implements DeadlineNotificationService {
  LocalDeadlineNotificationService({
    Clock? clock,
    LocalNotificationBackend? backend,
  })  : _clock = clock ?? const SystemClock(),
        _backend = backend ?? FlutterLocalNotificationBackend();

  static const _channelId = 'accitrack_deadlines';
  static const _channelName = 'Declaration deadlines';
  static const _channelDesc =
      'Local reminders before the accident declaration deadline expires.';

  final Clock _clock;
  final LocalNotificationBackend _backend;

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
  }

  @override
  Future<void> scheduleForTarget({
    required String targetId,
    required DateTime deadlineAt,
    String localeCode = 'fr',
    String? deepLinkRoute,
  }) async {
    await cancelForTarget(targetId);

    final reminders = DeadlineNotificationHelper.buildFutureReminders(
      targetId: targetId,
      deadlineAt: deadlineAt,
      now: _clock.now(),
      localeCode: localeCode,
      payload: deepLinkRoute,
    );

    final details = _details();
    for (final reminder in reminders) {
      await _backend.zonedSchedule(
        id: reminder.id,
        scheduledDate: reminder.scheduledAt,
        details: details,
        title: reminder.title,
        body: reminder.body,
        payload: reminder.payload,
      );
    }
  }

  @override
  Future<void> cancelForTarget(String targetId) async {
    for (final offset in DeadlineReminderOffset.values) {
      final id = DeadlineNotificationHelper.notificationId(targetId, offset);
      await _backend.cancel(id);
    }
  }

  @override
  Future<bool> hasPermission() => _backend.areNotificationsEnabled();

  @override
  Future<bool> requestPermission() => _backend.requestNotificationsPermission();
}

class FakeDeadlineNotificationService implements DeadlineNotificationService {
  FakeDeadlineNotificationService({
    Clock? clock,
    bool initialPermission = true,
  })  : _clock = clock ?? const SystemClock(),
        _permission = initialPermission;

  final Clock _clock;
  bool _permission;
  int requestPermissionCalls = 0;

  final List<ScheduledDeadlineReminder> scheduled = [];
  final List<String> cancelledTargets = [];

  @override
  Future<void> scheduleForTarget({
    required String targetId,
    required DateTime deadlineAt,
    String localeCode = 'fr',
    String? deepLinkRoute,
  }) async {
    scheduled.removeWhere((r) => r.targetId == targetId);
    final reminders = DeadlineNotificationHelper.buildFutureReminders(
      targetId: targetId,
      deadlineAt: deadlineAt,
      now: _clock.now(),
      localeCode: localeCode,
      payload: deepLinkRoute,
    );
    scheduled.addAll(reminders);
  }

  @override
  Future<void> cancelForTarget(String targetId) async {
    cancelledTargets.add(targetId);
    scheduled.removeWhere((r) => r.targetId == targetId);
  }

  @override
  Future<bool> hasPermission() async => _permission;

  @override
  Future<bool> requestPermission() async {
    requestPermissionCalls++;
    _permission = true;
    return true;
  }
}
