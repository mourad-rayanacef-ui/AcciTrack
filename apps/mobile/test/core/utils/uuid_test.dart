import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/utils/uuid.dart';

void main() {
  group('generateUuidV4', () {
    test('produces RFC 4122 v4 formatted UUIDs', () {
      final uuidRegex = RegExp(
        '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-'
        r'[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      final id1 = generateUuidV4(Random(42));
      final id2 = generateUuidV4(Random(43));

      expect(uuidRegex.hasMatch(id1), isTrue);
      expect(uuidRegex.hasMatch(id2), isTrue);
      expect(id1, isNot(equals(id2)));
    });
  });
}
