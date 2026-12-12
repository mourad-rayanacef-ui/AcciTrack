import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/utils/dz_phone.dart';

void main() {
  group('DzPhone', () {
    test('validates correct Algerian mobile numbers', () {
      expect(DzPhone.isValid('0550123456'), isTrue); // Ooredoo
      expect(DzPhone.isValid('0661123456'), isTrue); // Mobilis
      expect(DzPhone.isValid('0770123456'), isTrue); // Djezzy
      expect(DzPhone.isValid('+213550123456'), isTrue);
      expect(DzPhone.isValid('+213661123456'), isTrue);
      expect(DzPhone.isValid('+213770123456'), isTrue);
      expect(DzPhone.isValid(' 05 50 12 34 56 '), isTrue);
      expect(DzPhone.isValid('05-50-12-34-56'), isTrue);
    });

    test('rejects invalid numbers', () {
      expect(DzPhone.isValid('0440123456'), isFalse); // Landline prefix
      expect(DzPhone.isValid('055012345'), isFalse); // Too short
      expect(DzPhone.isValid('05501234567'), isFalse); // Too long
      expect(DzPhone.isValid('+33612345678'), isFalse); // French number
      expect(DzPhone.isValid('abcdefghij'), isFalse);
      expect(DzPhone.isValid(''), isFalse);
    });

    test('normalizes numbers to E.164 format', () {
      expect(DzPhone.normalize('0550123456'), equals('+213550123456'));
      expect(DzPhone.normalize('0661 12-34-56'), equals('+213661123456'));
      expect(DzPhone.normalize('+213770123456'), equals('+213770123456'));
      expect(DzPhone.normalize('invalid'), isNull);
    });

    test('formats numbers for human display', () {
      expect(DzPhone.format('0550123456'), equals('+213 550 12 34 56'));
      expect(DzPhone.format('+213661123456'), equals('+213 661 12 34 56'));
    });
  });
}
