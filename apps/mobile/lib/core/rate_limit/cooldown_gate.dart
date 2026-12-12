import 'package:mobile/core/utils/clock.dart';

final class CooldownGate {
  CooldownGate({
    required this.cooldown,
    this.maxAttempts = 5,
    this.windowDuration = const Duration(hours: 1),
    Clock? clock,
  }) : _clock = clock ?? const SystemClock();

  final Duration cooldown;
  final int maxAttempts;
  final Duration windowDuration;
  final Clock _clock;

  final _attempts = <DateTime>[];
  DateTime? _lastAttempt;

  bool get canAttempt {
    final now = _clock.now();

    if (_lastAttempt != null && now.difference(_lastAttempt!) < cooldown) {
      return false;
    }

    _attempts.removeWhere((t) => now.difference(t) > windowDuration);

    return _attempts.length < maxAttempts;
  }

  Duration get remainingCooldown {
    if (_lastAttempt == null) return Duration.zero;
    final elapsed = _clock.now().difference(_lastAttempt!);
    final remaining = cooldown - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  bool recordAttempt() {
    if (!canAttempt) return false;
    final now = _clock.now();
    _lastAttempt = now;
    _attempts.add(now);
    return true;
  }

  void reset() {
    _attempts.clear();
    _lastAttempt = null;
  }
}
