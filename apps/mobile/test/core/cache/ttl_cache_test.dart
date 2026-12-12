import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/cache/cache_policy.dart';
import 'package:mobile/core/cache/ttl_cache.dart';
import 'package:mobile/core/utils/clock.dart';

void main() {
  group('TtlCache', () {
    test('stores and retrieves unexpired values', () {
      final clock = TestClock(DateTime(2026, 11, 1, 12));
      final cache = TtlCache<String, String>(clock: clock);

      cache.put('insurer1', 'SAA', CachePolicy.referenceData);
      expect(cache.containsKey('insurer1'), isTrue);
      expect(cache.get('insurer1'), 'SAA');
    });

    test('expires items after TTL elapsed', () {
      final clock = TestClock(DateTime(2026, 11, 1, 12));
      final cache = TtlCache<String, String>(clock: clock);

      cache.put('short', 'value', const Duration(minutes: 5));

      clock.advance(const Duration(minutes: 4));
      expect(cache.get('short'), 'value');

      clock.advance(const Duration(minutes: 2));
      expect(cache.get('short'), isNull);
      expect(cache.containsKey('short'), isFalse);
    });

    test('evict and clear remove entries', () {
      final cache = TtlCache<String, int>();
      cache.put('a', 1, const Duration(hours: 1));
      cache.put('b', 2, const Duration(hours: 1));
      expect(cache.size, 2);

      cache.evict('a');
      expect(cache.containsKey('a'), isFalse);
      expect(cache.size, 1);

      cache.clear();
      expect(cache.size, 0);
    });
  });
}
