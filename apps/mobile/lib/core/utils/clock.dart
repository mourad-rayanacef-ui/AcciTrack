abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

final class TestClock implements Clock {
  TestClock([DateTime? initialTime])
      : currentTime = initialTime ?? DateTime(2026, 11, 1, 12);

  DateTime currentTime;

  @override
  DateTime now() => currentTime;

  void advance(Duration duration) {
    currentTime = currentTime.add(duration);
  }
}
