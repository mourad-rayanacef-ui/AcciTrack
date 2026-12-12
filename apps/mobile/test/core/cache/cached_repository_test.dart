import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/cache/cached_repository.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';

class FakeClock implements Clock {
  DateTime nowTime = DateTime(2026, 1, 1, 12);

  @override
  DateTime now() => nowTime;

  void advance(Duration duration) {
    nowTime = nowTime.add(duration);
  }
}

void main() {
  late FakeClock clock;
  late MemoryKvCacheStore kvStore;
  late CachedRepository<String, List<String>> repo;

  setUp(() {
    clock = FakeClock();
    kvStore = MemoryKvCacheStore(clock: clock);
    repo = CachedRepository<String, List<String>>(
      cacheKeyPrefix: 'test_prefix',
      serializer: jsonEncode,
      deserializer: (json) => List<String>.from(jsonDecode(json) as List),
      ttl: const Duration(minutes: 10),
      kvCacheStore: kvStore,
    );
  });

  group('CachedRepository Tests', () {
    test('fetches from remote on cache miss and stores in L1 and L2', () async {
      var fetchCount = 0;
      Future<Result<List<String>>> fetcher(String key) async {
        fetchCount++;
        return const Ok(['item1', 'item2']);
      }

      final res1 = await repo.get('key_a', fetcher: fetcher);
      expect(res1, isA<Ok<List<String>>>());
      expect((res1 as Ok<List<String>>).value, equals(['item1', 'item2']));
      expect(fetchCount, equals(1));

      // Second call hits memory cache (L1), fetcher not called
      final res2 = await repo.get('key_a', fetcher: fetcher);
      expect((res2 as Ok<List<String>>).value, equals(['item1', 'item2']));
      expect(fetchCount, equals(1));
    });

    test('recovers from L2 cache when L1 is empty', () async {
      var fetchCount = 0;
      Future<Result<List<String>>> fetcher(String key) async {
        fetchCount++;
        return const Ok(['l2_val']);
      }

      await repo.get('key_b', fetcher: fetcher);
      expect(fetchCount, equals(1));

      // Clear memory cache only
      repo.clearMemory();

      // Next call fetches from L2 without calling remote fetcher
      final res = await repo.get('key_b', fetcher: fetcher);
      expect((res as Ok<List<String>>).value, equals(['l2_val']));
      expect(fetchCount, equals(1));
    });

    test(
      'stale-while-revalidate returns stale L2 immediately and fetches in bg',
      () async {
        var fetchCount = 0;
        Future<Result<List<String>>> fetcher(String key) async {
          fetchCount++;
          return Ok(['v$fetchCount']);
        }

        await repo.get('swr_key', fetcher: fetcher);
        expect(fetchCount, equals(1));

        // Advance clock past TTL (10 min)
        clock.advance(const Duration(minutes: 15));
        repo.clearMemory();

        // Call should return stale value immediately, and start revalidation
        final resStale = await repo.get('swr_key', fetcher: fetcher);
        expect((resStale as Ok<List<String>>).value, equals(['v1']));

        // Yield event loop to let unawaited revalidation finish
        await Future<void>.delayed(Duration.zero);
        expect(fetchCount, equals(2));
      },
    );

    test('invalidate clears both L1 and L2', () async {
      var fetchCount = 0;
      Future<Result<List<String>>> fetcher(String key) async {
        fetchCount++;
        return const Ok(['val']);
      }

      await repo.get('inv_key', fetcher: fetcher);
      expect(fetchCount, equals(1));

      await repo.invalidate('inv_key');

      await repo.get('inv_key', fetcher: fetcher);
      expect(fetchCount, equals(2));
    });

    test('propagates Err when remote fetch fails on miss', () async {
      Future<Result<List<String>>> fetcher(String key) async {
        return const Err(NetworkFailure());
      }

      final res = await repo.get('err_key', fetcher: fetcher);
      expect(res, isA<Err<List<String>>>());
    });
  });
}
