import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/rate_limit/cooldown_gate.dart';
import 'package:mobile/core/rate_limit/debouncer.dart';
import 'package:mobile/core/rate_limit/throttler.dart';
import 'package:mobile/core/utils/clock.dart';

void main() {
  group('Rate limiting utilities', () {
    test('Throttler allows execution only after interval', () {
      final clock = TestClock(DateTime(2026, 11, 1, 12));
      final throttler = Throttler(const Duration(seconds: 1), clock: clock);
      var executed = 0;

      expect(throttler.throttle(() => executed++), isTrue);
      expect(executed, 1);

      expect(throttler.throttle(() => executed++), isFalse);
      expect(executed, 1);

      clock.advance(const Duration(seconds: 2));
      expect(throttler.throttle(() => executed++), isTrue);
      expect(executed, 2);
    });

    test('Debouncer delays execution until delay expires', () async {
      final debouncer = Debouncer(const Duration(milliseconds: 50));
      var count = 0;

      debouncer.run(() => count++);
      debouncer.run(() => count++);
      debouncer.run(() => count++);

      expect(debouncer.isPending, isTrue);
      expect(count, 0);

      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(count, 1);
      expect(debouncer.isPending, isFalse);
    });

    test('CooldownGate enforces attempt interval and hourly quota', () {
      final clock = TestClock(DateTime(2026, 11, 1, 12));
      final gate = CooldownGate(
        cooldown: const Duration(seconds: 60),
        maxAttempts: 3,
        clock: clock,
      );

      expect(gate.canAttempt, isTrue);
      expect(gate.recordAttempt(), isTrue);

      expect(gate.canAttempt, isFalse);
      expect(gate.recordAttempt(), isFalse);
      expect(gate.remainingCooldown.inSeconds, 60);

      clock.advance(const Duration(seconds: 61));
      expect(gate.canAttempt, isTrue);
      expect(gate.recordAttempt(), isTrue);

      clock.advance(const Duration(seconds: 61));
      expect(gate.canAttempt, isTrue);
      expect(gate.recordAttempt(), isTrue);

      clock.advance(const Duration(seconds: 61));
      expect(gate.canAttempt, isFalse);
      expect(gate.recordAttempt(), isFalse);

      clock.advance(const Duration(hours: 2));
      expect(gate.canAttempt, isTrue);
      expect(gate.recordAttempt(), isTrue);
    });
  });
}
