import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/utils/clock.dart';

abstract interface class KvCacheStore {
  Future<String?> get(String key, {bool allowStale = false});
  Future<bool> isExpired(String key);
  Future<void> put(String key, String valueJson, Duration ttl);
  Future<void> delete(String key);
  Future<void> clear();
}

class DriftKvCacheStore implements KvCacheStore {
  DriftKvCacheStore(this._db, {Clock? clock})
      : _clock = clock ?? const SystemClock();

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<String?> get(String key, {bool allowStale = false}) async {
    final query = _db.select(_db.kvCacheTable)
      ..where((t) => t.key.equals(key));
    final entry = await query.getSingleOrNull();
    if (entry == null) return null;

    final nowSec = _clock.now().millisecondsSinceEpoch ~/ 1000;
    final isExpired = nowSec >= (entry.fetchedAt + entry.ttlSeconds);

    if (isExpired && !allowStale) {
      return null;
    }

    return entry.valueJson;
  }

  @override
  Future<bool> isExpired(String key) async {
    final query = _db.select(_db.kvCacheTable)
      ..where((t) => t.key.equals(key));
    final entry = await query.getSingleOrNull();
    if (entry == null) return true;

    final nowSec = _clock.now().millisecondsSinceEpoch ~/ 1000;
    return nowSec >= (entry.fetchedAt + entry.ttlSeconds);
  }

  @override
  Future<void> put(String key, String valueJson, Duration ttl) async {
    final nowSec = _clock.now().millisecondsSinceEpoch ~/ 1000;
    await _db.into(_db.kvCacheTable).insertOnConflictUpdate(
          KvCacheTableCompanion.insert(
            key: key,
            valueJson: valueJson,
            fetchedAt: nowSec,
            ttlSeconds: ttl.inSeconds,
          ),
        );
  }

  @override
  Future<void> delete(String key) async {
    await (_db.delete(_db.kvCacheTable)..where((t) => t.key.equals(key))).go();
  }

  @override
  Future<void> clear() async {
    await _db.delete(_db.kvCacheTable).go();
  }
}

class MemoryKvCacheStore implements KvCacheStore {
  MemoryKvCacheStore({Clock? clock}) : _clock = clock ?? const SystemClock();

  final Clock _clock;
  final _store = <String, _MemoryEntry>{};

  @override
  Future<String?> get(String key, {bool allowStale = false}) async {
    final entry = _store[key];
    if (entry == null) return null;

    final nowSec = _clock.now().millisecondsSinceEpoch ~/ 1000;
    final isExpired = nowSec >= (entry.fetchedAt + entry.ttlSeconds);

    if (isExpired && !allowStale) {
      return null;
    }

    return entry.valueJson;
  }

  @override
  Future<bool> isExpired(String key) async {
    final entry = _store[key];
    if (entry == null) return true;

    final nowSec = _clock.now().millisecondsSinceEpoch ~/ 1000;
    return nowSec >= (entry.fetchedAt + entry.ttlSeconds);
  }

  @override
  Future<void> put(String key, String valueJson, Duration ttl) async {
    final nowSec = _clock.now().millisecondsSinceEpoch ~/ 1000;
    _store[key] = _MemoryEntry(
      valueJson: valueJson,
      fetchedAt: nowSec,
      ttlSeconds: ttl.inSeconds,
    );
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}

class _MemoryEntry {
  const _MemoryEntry({
    required this.valueJson,
    required this.fetchedAt,
    required this.ttlSeconds,
  });

  final String valueJson;
  final int fetchedAt;
  final int ttlSeconds;
}
