import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/connection/database_connection.dart';
import 'package:mobile/core/database/database_key_storage.dart';

final databaseKeyStorageProvider = Provider<DatabaseKeyStorage>((ref) {
  return const SecureDatabaseKeyStorage();
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final keyStorage = ref.watch(databaseKeyStorageProvider);
  final executor = LazyDatabase(() async {
    final key = await keyStorage.getOrCreateKey();
    return openDatabaseConnection(encryptionKey: key);
  });
  final db = AppDatabase(executor);
  ref.onDispose(db.close);
  return db;
});
