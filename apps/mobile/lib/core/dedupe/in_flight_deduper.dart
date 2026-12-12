import 'dart:async';

final class InFlightDeduper {
  final _inFlight = <String, Future<Object?>>{};

  Future<T> run<T>(String key, Future<T> Function() action) {
    final existing = _inFlight[key];
    if (existing != null) {
      return existing as Future<T>;
    }

    final future = action().whenComplete(() {
      _inFlight.remove(key);
    });

    _inFlight[key] = future;
    return future;
  }

  bool isInFlight(String key) => _inFlight.containsKey(key);

  void clear() => _inFlight.clear();
}
