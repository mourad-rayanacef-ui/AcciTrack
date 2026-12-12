import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class DatabaseKeyStorage {
  Future<String> getOrCreateKey();
  Future<void> clearKey();
}

class SecureDatabaseKeyStorage implements DatabaseKeyStorage {
  const SecureDatabaseKeyStorage({
    FlutterSecureStorage? secureStorage,
    this.storageKey = 'accitrack_db_key_v1',
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;
  final String storageKey;

  @override
  Future<String> getOrCreateKey() async {
    final existingKey = await _secureStorage.read(key: storageKey);
    if (existingKey != null && existingKey.isNotEmpty) {
      return existingKey;
    }

    final newKey = _generateSecurePassphrase();
    await _secureStorage.write(key: storageKey, value: newKey);
    return newKey;
  }

  @override
  Future<void> clearKey() async {
    await _secureStorage.delete(key: storageKey);
  }

  String _generateSecurePassphrase() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }
}
