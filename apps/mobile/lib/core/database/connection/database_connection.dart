import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<QueryExecutor> openDatabaseConnection({
  required String encryptionKey,
  String dbName = 'accitrack.db',
  bool inMemory = false,
}) async {
  if (inMemory) {
    return NativeDatabase.memory();
  }

  final dbFolder = await getApplicationDocumentsDirectory();
  final file = File(p.join(dbFolder.path, dbName));

  return NativeDatabase.createInBackground(
    file,
    setup: (rawDb) {

      final escapedKey = encryptionKey.replaceAll("'", "''");
      rawDb.execute("PRAGMA key = '$escapedKey';");
    },
  );
}

QueryExecutor constructDatabaseConnection({
  required String encryptionKey,
  String dbName = 'accitrack.db',
  bool inMemory = false,
}) {
  if (inMemory) {
    return NativeDatabase.memory();
  }

  return LazyDatabase(
    () => openDatabaseConnection(
      encryptionKey: encryptionKey,
      dbName: dbName,
    ),
  );
}
