import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/security/domain/services/pin_validator.dart';

void main() {
  group('PinValidator', () {
    test('rejects non-4-digit strings', () {
      expect(PinValidator.isValidFormat(''), isFalse);
      expect(PinValidator.isValidFormat('123'), isFalse);
      expect(PinValidator.isValidFormat('12345'), isFalse);
      expect(PinValidator.isValidFormat('abcd'), isFalse);
      expect(PinValidator.isValidFormat('12a4'), isFalse);
    });

    test('accepts 4 numeric digits', () {
      expect(PinValidator.isValidFormat('1234'), isTrue);
      expect(PinValidator.isValidFormat('9876'), isTrue);
      expect(PinValidator.isValidFormat('8261'), isTrue);
    });

    test('detects repeated trivial PINs', () {
      expect(PinValidator.isTrivial('0000'), isTrue);
      expect(PinValidator.isTrivial('1111'), isTrue);
      expect(PinValidator.isTrivial('7777'), isTrue);
      expect(PinValidator.isTrivial('9999'), isTrue);
    });

    test('detects sequential ascending and descending PINs', () {
      expect(PinValidator.isTrivial('0123'), isTrue);
      expect(PinValidator.isTrivial('1234'), isTrue);
      expect(PinValidator.isTrivial('6789'), isTrue);
      expect(PinValidator.isTrivial('4321'), isTrue);
      expect(PinValidator.isTrivial('9876'), isTrue);
      expect(PinValidator.isTrivial('3210'), isTrue);
    });

    test('detects pattern trivial PINs', () {
      expect(PinValidator.isTrivial('1212'), isTrue);
      expect(PinValidator.isTrivial('2580'), isTrue);
    });

    test('allows strong non-trivial PINs', () {
      expect(PinValidator.isTrivial('7419'), isFalse);
      expect(PinValidator.isTrivial('9381'), isFalse);
      expect(PinValidator.isTrivial('2048'), isFalse);
      expect(PinValidator.isTrivial('5824'), isFalse);
    });

    test('validate returns specific error codes', () {
      expect(PinValidator.validate('12'), equals('invalid_format'));
      expect(PinValidator.validate('1234'), equals('trivial_pin'));
      expect(PinValidator.validate('0000'), equals('trivial_pin'));
      expect(PinValidator.validate('8261'), isNull);
    });
  });
}
