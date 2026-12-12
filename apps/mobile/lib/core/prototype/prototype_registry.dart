import 'package:mobile/core/prototype/prototype.dart';

final class PrototypeRegistry<T extends Prototype<T>> {
  final _items = <String, T>{};

  void register(String key, T prototype) {
    _items[key] = prototype;
  }

  bool containsKey(String key) => _items.containsKey(key);

  T spawn(String key, {T Function(T proto)? tweak}) {
    final original = _items[key];
    if (original == null) {
      throw ArgumentError.value(
        key,
        'key',
        'Prototype not found in registry',
      );
    }
    final copy = original.clone();
    return tweak == null ? copy : tweak(copy);
  }

  void clear() => _items.clear();

  Iterable<String> get keys => _items.keys;
}
