import 'package:mobile/core/utils/clock.dart';

final class Throttler {
  Throttler(
    this.interval, {
    Clock? clock,
  }) : _clock = clock ?? const SystemClock();

  final Duration interval;
  final Clock _clock;
  DateTime? _lastExecutionTime;

  bool throttle(void Function() action) {
    final now = _clock.now();
    if (_lastExecutionTime == null ||
        now.difference(_lastExecutionTime!) >= interval) {
      _lastExecutionTime = now;
      action();
      return true;
    }
    return false;
  }

  void reset() {
    _lastExecutionTime = null;
  }
}
