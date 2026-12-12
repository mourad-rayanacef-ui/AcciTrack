import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/database/app_database.dart';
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
  late AppDatabase db;
  late FakeClock clock;
  late DriftKvCacheStore driftStore;
  late MemoryKvCacheStore memoryStore;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FakeClock();
    driftStore = DriftKvCacheStore(db, clock: clock);
    memoryStore = MemoryKvCacheStore(clock: clock);
  });

  tearDown(() async {
    await db.close();
  });

  group('KvCacheStore Tests (Drift & Memory)', () {
    test('DriftKvCacheStore stores and retrieves unexpired values', () async {
      await driftStore.put(
        'key1',
        '{"data":"value1"}',
        const Duration(hours: 1),
      );

      final value = await driftStore.get('key1');
      expect(value, equals('{"data":"value1"}'));
      expect(await driftStore.isExpired('key1'), isFalse);
    });

    test(
      'DriftKvCacheStore respects TTL and allows stale read when requested',
      () async {
        await driftStore.put(
          'key2',
          '{"data":"value2"}',
          const Duration(seconds: 10),
        );

        clock.advance(const Duration(seconds: 15));

        expect(await driftStore.isExpired('key2'), isTrue);
        // Stale not allowed -> null
        expect(await driftStore.get('key2'), isNull);
        // Stale allowed -> returns value
        expect(
          await driftStore.get('key2', allowStale: true),
          equals('{"data":"value2"}'),
        );
      },
    );

    test('DriftKvCacheStore delete and clear', () async {
      await driftStore.put('k1', 'v1', const Duration(hours: 1));
      await driftStore.put('k2', 'v2', const Duration(hours: 1));

      await driftStore.delete('k1');
      expect(await driftStore.get('k1'), isNull);
      expect(await driftStore.get('k2'), equals('v2'));

      await driftStore.clear();
      expect(await driftStore.get('k2'), isNull);
    });

    test('MemoryKvCacheStore parity with Drift store', () async {
      await memoryStore.put('mk1', 'mv1', const Duration(seconds: 5));
      expect(await memoryStore.get('mk1'), equals('mv1'));

      clock.advance(const Duration(seconds: 6));
      expect(await memoryStore.isExpired('mk1'), isTrue);
      expect(await memoryStore.get('mk1'), isNull);
      expect(await memoryStore.get('mk1', allowStale: true), equals('mv1'));

      await memoryStore.delete('mk1');
      expect(await memoryStore.get('mk1', allowStale: true), isNull);
    });
  });
}
