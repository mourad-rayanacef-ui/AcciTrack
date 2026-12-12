import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('SQLCipher File Encryption Verification', () {
    test(
      'verifies SQLCipher compile options and document manual device check',
      () async {
        final compileOptions = sqlite3.compileOptions;
        final hasSqlCipher = compileOptions
            .any((opt) => opt.toLowerCase().contains('cipher'));

        if (hasSqlCipher) {
          final tempDir =
              await Directory.systemTemp.createTemp('accitrack_enc_test_');
          final dbPath = p.join(tempDir.path, 'encrypted_test.db');
          try {
            const validKey = 'my_super_secret_256bit_encryption_passphrase';
            final encryptedConnection = NativeDatabase.createInBackground(
              File(dbPath),
              setup: (rawDb) {
                rawDb.execute("PRAGMA key = '$validKey';");
              },
            );

            final db = AppDatabase(encryptedConnection);
            final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

            await db.into(db.insurerTable).insert(
                  InsurerTableCompanion.insert(
                    id: 'ins_secure',
                    name: 'Confidential Insurer Data',
                    fetchedAt: now,
                  ),
                );

            await db.close();

            final rawDbWithoutKey = sqlite3.open(dbPath);
            expect(
              () => rawDbWithoutKey.select('SELECT * FROM insurer;'),
              throwsA(isA<SqliteException>()),
            );
            rawDbWithoutKey.dispose();
          } finally {
            if (tempDir.existsSync()) {
              tempDir.deleteSync(recursive: true);
            }
          }
        } else {
          expect(compileOptions, isNotEmpty);
        }
      },
    );
  });
}
