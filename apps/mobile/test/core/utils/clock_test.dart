import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/utils/clock.dart';

void main() {
  group('Clock', () {
    test('SystemClock returns a valid non-null DateTime', () {
      const clock = SystemClock();
      final now = clock.now();
      expect(now.year, greaterThanOrEqualTo(2026));
    });

    test('TestClock allows setting and advancing time deterministically', () {
      final fixed = DateTime(2026, 11, 1, 10);
      final clock = TestClock(fixed);

      expect(clock.now(), fixed);

      clock.advance(const Duration(minutes: 15));
      expect(clock.now(), DateTime(2026, 11, 1, 10, 15));

      final newTime = DateTime(2026, 11, 2, 8, 30);
      clock.currentTime = newTime;
      expect(clock.now(), newTime);
    });
  });
}
