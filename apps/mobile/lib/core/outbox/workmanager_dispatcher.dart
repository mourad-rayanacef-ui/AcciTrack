import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/config/firebase_bootstrap.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/connection/database_connection.dart';
import 'package:mobile/core/database/database_key_storage.dart';
import 'package:mobile/core/outbox/drift_outbox_repository.dart';
import 'package:mobile/core/outbox/firebase_command_transport.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_worker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

const String outboxDrainTaskUniqueName = 'accitrack.outbox.drain';
const String outboxDrainTaskName = 'accitrack_outbox_drain';
const String _prefsFlavorKey = 'accitrack.active_flavor';
const String _prefsWifiOnlyKey = 'accitrack.upload_on_wifi_only';

typedef BackgroundTransportFactory = CommandTransport Function(
  AppDatabase db,
  String flavor,
);

CommandTransport Function(AppDatabase db, String flavor)
    _backgroundTransportFactory =
    (db, flavor) => FirebaseCommandTransport(db: db);

void configureBackgroundOutboxTransport(BackgroundTransportFactory factory) {
  _backgroundTransportFactory = factory;
}

@pragma('vm:entry-point')
void outboxCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();

    final prefs = await SharedPreferences.getInstance();
    final flavor = inputData?['flavor']?.toString() ??
        prefs.getString(_prefsFlavorKey) ??
        AppEnv.flavor;

    if (flavor == 'proto') {
      return true;
    }

    await initFirebaseForFlavor(flavor);

    const keyStorage = SecureDatabaseKeyStorage();
    final dbKey = await keyStorage.getOrCreateKey();
    final db = AppDatabase(
      LazyDatabase(() async => openDatabaseConnection(encryptionKey: dbKey)),
    );
    final connectivity = DeviceConnectivityService();

    try {
      final repo = DriftOutboxRepository(db: db);
      final transport = _backgroundTransportFactory(db, flavor);
      final wifiOnly = prefs.getBool(_prefsWifiOnlyKey) ?? false;

      final worker = OutboxWorker(
        repository: repo,
        transport: transport,
        connectivity: connectivity,
        isWifiOnlyEnabled: () => wifiOnly,
      );

      final report = await worker.drain();
      return report.retriedCount == 0 && !report.skippedOffline;
    } catch (_) {
      return false;
    } finally {
      connectivity.dispose();
      await db.close();
    }
  });
}

final class OutboxScheduler {
  const OutboxScheduler({required String flavor}) : _flavor = flavor;

  final String _flavor;

  bool get _isSupported => !kIsWeb && _flavor != 'proto' && Platform.isAndroid;

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsFlavorKey, _flavor);
    } catch (_) {}

    if (!_isSupported) return;
    try {
      await Workmanager().initialize(outboxCallbackDispatcher);
    } catch (_) {}
  }

  Future<void> syncWifiOnlyPreference({required bool wifiOnly}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsWifiOnlyKey, wifiOnly);
    } catch (_) {}
  }

  Future<void> scheduleDrain({bool requireUnmetered = false}) async {
    if (!_isSupported) return;
    try {
      await Workmanager().registerOneOffTask(
        outboxDrainTaskUniqueName,
        outboxDrainTaskName,
        inputData: <String, dynamic>{'flavor': _flavor},
        existingWorkPolicy: ExistingWorkPolicy.replace,
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(seconds: 10),
        constraints: Constraints(
          networkType: requireUnmetered
              ? NetworkType.unmetered
              : NetworkType.connected,
        ),
      );
    } catch (_) {}
  }
}
