import 'package:mobile/core/utils/clock.dart';

final class _CacheEntry<V> {
  const _CacheEntry({required this.value, required this.expiry});
  final V value;
  final DateTime expiry;

  bool isExpired(DateTime now) => now.isAfter(expiry);
}

final class TtlCache<K, V> {
  TtlCache({Clock? clock}) : _clock = clock ?? const SystemClock();

  final Clock _clock;
  final _entries = <K, _CacheEntry<V>>{};

  V? get(K key) {
    final entry = _entries[key];
    if (entry == null) return null;

    if (entry.isExpired(_clock.now())) {
      _entries.remove(key);
      return null;
    }
    return entry.value;
  }

  void put(K key, V value, Duration ttl) {
    _entries[key] = _CacheEntry(
      value: value,
      expiry: _clock.now().add(ttl),
    );
  }

  bool containsKey(K key) => get(key) != null;

  void evict(K key) => _entries.remove(key);

  void clear() => _entries.clear();

  int get size => _entries.length;
}
