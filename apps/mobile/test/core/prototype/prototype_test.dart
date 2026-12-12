import 'package:equatable/equatable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/prototype/deep_copy.dart';
import 'package:mobile/core/prototype/prototype.dart';
import 'package:mobile/core/prototype/prototype_registry.dart';

final class SampleItem extends Equatable implements Prototype<SampleItem> {
  const SampleItem({required this.id, required this.data});
  final String id;
  final Map<String, Object?> data;

  @override
  SampleItem clone() => SampleItem(
        id: id,
        data: deepCopy(data)! as Map<String, Object?>,
      );

  @override
  List<Object?> get props => [id, data];
}

void main() {
  group('Prototype & deepCopy', () {
    test('deepCopy clones nested structures without shared references', () {
      final original = {
        'name': 'Accident report',
        'details': {
          'step': 1,
          'witnesses': ['Ali', 'Omar'],
        },
      };

      final copy = deepCopy(original)! as Map<String, Object?>;
      expect(copy, original);

      // Mutate copy
      (copy['details']! as Map<String, Object?>)['step'] = 2;
      ((copy['details']! as Map<String, Object?>)['witnesses']! as List)
          .add('Khaled');

      expect((original['details']! as Map<String, Object?>)['step'], 1);
      expect(
        ((original['details']! as Map<String, Object?>)['witnesses']! as List)
            .length,
        2,
      );
    });

    test('PrototypeRegistry registers and spawns deep clones', () {
      final registry = PrototypeRegistry<SampleItem>();
      const proto = SampleItem(
        id: 'draft_1',
        data: {'status': 'draft', 'score': 100},
      );

      registry.register('proto_draft', proto);
      expect(registry.containsKey('proto_draft'), isTrue);

      final spawned = registry.spawn('proto_draft');
      expect(spawned, proto);
      expect(identical(spawned, proto), isFalse);

      final tweaked = registry.spawn(
        'proto_draft',
        tweak: (item) => SampleItem(id: 'draft_tweaked', data: item.data),
      );
      expect(tweaked.id, 'draft_tweaked');
    });

    test('PrototypeRegistry throws when key not found', () {
      final registry = PrototypeRegistry<SampleItem>();
      expect(() => registry.spawn('nonexistent'), throwsArgumentError);
    });
  });
}
