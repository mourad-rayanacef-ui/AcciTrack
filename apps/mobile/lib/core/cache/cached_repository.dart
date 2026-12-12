import 'dart:async';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/cache/ttl_cache.dart';
import 'package:mobile/core/result/result.dart';

class CachedRepository<K, V> {
  CachedRepository({
    required this.cacheKeyPrefix,
    required this.serializer,
    required this.deserializer,
    required this.ttl,
    required KvCacheStore kvCacheStore,
    TtlCache<String, V>? memoryCache,
    this.staleWhileRevalidate = true,
  })  : _kvCacheStore = kvCacheStore,
        _memoryCache = memoryCache ?? TtlCache<String, V>();

  final String cacheKeyPrefix;
  final String Function(V value) serializer;
  final V Function(String json) deserializer;
  final Duration ttl;
  final bool staleWhileRevalidate;

  final KvCacheStore _kvCacheStore;
  final TtlCache<String, V> _memoryCache;

  String _buildKey(K key) => '$cacheKeyPrefix:$key';

  Future<Result<V>> get(
    K key, {
    required Future<Result<V>> Function(K key) fetcher,
  }) async {
    final storageKey = _buildKey(key);

    final memHit = _memoryCache.get(storageKey);
    if (memHit != null) {
      return Ok(memHit);
    }

    final isExpired = await _kvCacheStore.isExpired(storageKey);
    final rawJson = await _kvCacheStore.get(
      storageKey,
      allowStale: staleWhileRevalidate,
    );

    if (rawJson != null) {
      try {
        final cachedValue = deserializer(rawJson);
        _memoryCache.put(storageKey, cachedValue, ttl);

        if (isExpired && staleWhileRevalidate) {

          unawaited(_revalidate(key, storageKey, fetcher));
        }

        return Ok(cachedValue);
      } catch (_) {

        await _kvCacheStore.delete(storageKey);
      }
    }

    final result = await fetcher(key);
    if (result case Ok(:final value)) {
      _memoryCache.put(storageKey, value, ttl);
      try {
        final json = serializer(value);
        await _kvCacheStore.put(storageKey, json, ttl);
      } catch (_) {

      }
    }

    return result;
  }

  Future<void> _revalidate(
    K key,
    String storageKey,
    Future<Result<V>> Function(K key) fetcher,
  ) async {
    final freshResult = await fetcher(key);
    if (freshResult case Ok(:final value)) {
      _memoryCache.put(storageKey, value, ttl);
      try {
        final json = serializer(value);
        await _kvCacheStore.put(storageKey, json, ttl);
      } catch (_) {}
    }
  }

  Future<void> invalidate(K key) async {
    final storageKey = _buildKey(key);
    _memoryCache.evict(storageKey);
    await _kvCacheStore.delete(storageKey);
  }

  void clearMemory() {
    _memoryCache.clear();
  }
}
