import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mobile/core/logging/app_logger.dart';
import 'package:mobile/core/notifications/notification_channels.dart';
import 'package:package_info_plus/package_info_plus.dart';

abstract interface class PushGateway {
  Stream<String> get onDeepLinkTap;

  Future<void> start({required String uid, required String localeCode});

  Future<void> stop();

  void dispose();
}

String? normalizeNotificationDeepLink(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.startsWith('/')) return trimmed;
  final uri = Uri.tryParse(trimmed);
  if (uri == null) return null;
  if (uri.scheme == 'accitrack') {
    final hostPart = uri.host.isNotEmpty ? '/${uri.host}' : '';
    final pathPart = uri.path;
    final queryPart = uri.hasQuery ? '?${uri.query}' : '';
    final combined = '$hostPart$pathPart$queryPart';
    return combined.isEmpty ? '/home' : combined;
  }
  return uri.path.isNotEmpty ? uri.path : null;
}

final class FakePushGateway implements PushGateway {
  final _deepLinks = StreamController<String>.broadcast();

  @override
  Stream<String> get onDeepLinkTap => _deepLinks.stream;

  void simulateTap(String deepLink) {
    final normalized = normalizeNotificationDeepLink(deepLink);
    if (normalized != null && !_deepLinks.isClosed) {
      _deepLinks.add(normalized);
    }
  }

  @override
  Future<void> start({required String uid, required String localeCode}) async {}

  @override
  Future<void> stop() async {}

  @override
  void dispose() {
    unawaited(_deepLinks.close());
  }
}

final class LocalPushGateway implements PushGateway {
  LocalPushGateway({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    FlutterLocalNotificationsPlugin? localPlugin,
    AppLogger logger = const ConsoleAppLogger(),
  })  : _firestore = firestore,
        _functions = functions,
        _plugin = localPlugin ?? FlutterLocalNotificationsPlugin(),
        _logger = logger;

  static const String _region = 'africa-south1';

  final FirebaseFirestore? _firestore;
  final FirebaseFunctions? _functions;
  final FlutterLocalNotificationsPlugin _plugin;
  final AppLogger _logger;
  final _deepLinks = StreamController<String>.broadcast();

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _notifSub;
  bool _initialized = false;
  bool _initialBatchSeen = false;
  final Set<String> _seenIds = <String>{};
  String? _activeUid;

  @override
  Stream<String> get onDeepLinkTap => _deepLinks.stream;

  Future<void> _ensurePluginInit() async {
    if (_initialized) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (resp) {
        final route = normalizeNotificationDeepLink(resp.payload);
        if (route != null && !_deepLinks.isClosed) {
          _deepLinks.add(route);
        }
      },
    );
    await NotificationChannels.registerAll(_plugin);
    _initialized = true;
  }

  @override
  Future<void> start({required String uid, required String localeCode}) async {
    if (uid.trim().isEmpty) return;
    if (_activeUid == uid && _notifSub != null) return;
    await stop();
    _activeUid = uid;
    _initialBatchSeen = false;
    _seenIds.clear();

    try {
      await _ensurePluginInit();
    } catch (_) {}

    unawaited(_registerEmulatorDeviceToken(uid: uid, localeCode: localeCode));

    final firestore = _firestore ?? FirebaseFirestore.instance;
    _notifSub = firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(15)
        .snapshots()
        .listen(
      (snap) {
        if (!_initialBatchSeen) {
          _initialBatchSeen = true;
          for (final doc in snap.docs) {
            _seenIds.add(doc.id);
          }
          return;
        }
        for (final change in snap.docChanges) {
          if (change.type != DocumentChangeType.added) continue;
          if (!_seenIds.add(change.doc.id)) continue;
          final data = change.doc.data();
          if (data != null) {
            unawaited(_showLocal(change.doc.id, data));
          }
        }
      },
      onError: (Object e) {
        _logger.warning('LocalPushGateway listener error: $e');
      },
    );
  }

  Future<void> _registerEmulatorDeviceToken({
    required String uid,
    required String localeCode,
  }) async {
    try {
      final info = await PackageInfo.fromPlatform();
      final platform = !kIsWeb && Platform.isIOS ? 'ios' : 'android';
      final functions =
          _functions ?? FirebaseFunctions.instanceFor(region: _region);
      await functions.httpsCallable('registerDevice').call<dynamic>(
        <String, dynamic>{
          'fcmToken': 'dev_emulator_${uid}_$platform',
          'platform': platform,
          'appVersion': info.version,
          'locale': localeCode,
        },
      );
    } catch (_) {}
  }

  Future<void> _showLocal(String docId, Map<String, dynamic> data) async {
    final title = data['titleKey']?.toString() ?? 'AcciTrack';
    final body = data['bodyKey']?.toString() ?? '';
    final type = data['type']?.toString() ?? 'status_changed';
    final channelId = data['channelId']?.toString() ??
        NotificationChannels.resolveChannelForType(type);
    final deepLink = data['deepLink']?.toString();

    final channel = NotificationChannels.all.firstWhere(
      (c) => c.id == channelId,
      orElse: () => NotificationChannels.all.first,
    );

    try {
      await _plugin.show(
        id: docId.hashCode & 0x7FFFFFFF,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: channel.importance,
            priority: Priority.high,
          ),
        ),
        payload: deepLink,
      );
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    _activeUid = null;
    await _notifSub?.cancel();
    _notifSub = null;
  }

  @override
  void dispose() {
    unawaited(stop());
    unawaited(_deepLinks.close());
  }
}

final class FcmPushGateway implements PushGateway {
  FcmPushGateway({
    FirebaseMessaging? messaging,
    FirebaseFunctions? functions,
    FlutterLocalNotificationsPlugin? localPlugin,
    AppLogger logger = const ConsoleAppLogger(),
  })  : _messaging = messaging,
        _functions = functions,
        _plugin = localPlugin ?? FlutterLocalNotificationsPlugin(),
        _logger = logger;

  static const String _region = 'africa-south1';

  final FirebaseMessaging? _messaging;
  final FirebaseFunctions? _functions;
  final FlutterLocalNotificationsPlugin _plugin;
  final AppLogger _logger;
  final _deepLinks = StreamController<String>.broadcast();

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;
  bool _initialized = false;

  @override
  Stream<String> get onDeepLinkTap => _deepLinks.stream;

  @override
  Future<void> start({required String uid, required String localeCode}) async {
    if (uid.trim().isEmpty) return;
    final messaging = _messaging ?? FirebaseMessaging.instance;

    try {
      await messaging.requestPermission();
      if (!_initialized) {
        const androidInit =
            AndroidInitializationSettings('@mipmap/ic_launcher');
        await _plugin.initialize(
          settings: const InitializationSettings(android: androidInit),
          onDidReceiveNotificationResponse: (resp) {
            final route = normalizeNotificationDeepLink(resp.payload);
            if (route != null && !_deepLinks.isClosed) {
              _deepLinks.add(route);
            }
          },
        );
        await NotificationChannels.registerAll(_plugin);
        _initialized = true;
      }

      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _registerToken(token: token, localeCode: localeCode);
      }
      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = messaging.onTokenRefresh.listen(
        (t) => unawaited(_registerToken(token: t, localeCode: localeCode)),
      );

      await _foregroundSub?.cancel();
      _foregroundSub = FirebaseMessaging.onMessage.listen((msg) {
        unawaited(_showForegroundMessage(msg));
      });

      await _openedAppSub?.cancel();
      _openedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((msg) {
        final route = normalizeNotificationDeepLink(
          msg.data['deepLink']?.toString(),
        );
        if (route != null && !_deepLinks.isClosed) {
          _deepLinks.add(route);
        }
      });

      final initial = await messaging.getInitialMessage();
      final initialRoute = normalizeNotificationDeepLink(
        initial?.data['deepLink']?.toString(),
      );
      if (initialRoute != null && !_deepLinks.isClosed) {
        _deepLinks.add(initialRoute);
      }
    } catch (e) {
      _logger.warning('FcmPushGateway start error: $e');
    }
  }

  Future<void> _registerToken({
    required String token,
    required String localeCode,
  }) async {
    try {
      final info = await PackageInfo.fromPlatform();
      final platform = !kIsWeb && Platform.isIOS ? 'ios' : 'android';
      final functions =
          _functions ?? FirebaseFunctions.instanceFor(region: _region);
      await functions.httpsCallable('registerDevice').call<dynamic>(
        <String, dynamic>{
          'fcmToken': token,
          'platform': platform,
          'appVersion': info.version,
          'locale': localeCode,
        },
      );
    } catch (_) {}
  }

  Future<void> _showForegroundMessage(RemoteMessage msg) async {
    final notif = msg.notification;
    if (notif == null) return;
    final channelId = msg.data['channelId']?.toString() ??
        NotificationChannels.resolveChannelForType(
          msg.data['type']?.toString() ?? '',
        );
    final channel = NotificationChannels.all.firstWhere(
      (c) => c.id == channelId,
      orElse: () => NotificationChannels.all.first,
    );
    await _plugin.show(
      id: msg.hashCode & 0x7FFFFFFF,
      title: notif.title ?? 'AcciTrack',
      body: notif.body ?? '',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: channel.importance,
          priority: Priority.high,
        ),
      ),
      payload: msg.data['deepLink']?.toString(),
    );
  }

  @override
  Future<void> stop() async {
    await _tokenRefreshSub?.cancel();
    await _foregroundSub?.cancel();
    await _openedAppSub?.cancel();
    _tokenRefreshSub = null;
    _foregroundSub = null;
    _openedAppSub = null;
  }

  @override
  void dispose() {
    unawaited(stop());
    unawaited(_deepLinks.close());
  }
}

@pragma('vm:entry-point')
Future<void> accitrackFcmBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
  }
}
