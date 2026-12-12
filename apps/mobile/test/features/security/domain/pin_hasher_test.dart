import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/security/domain/services/pin_hasher.dart';

void main() {
  group('PinHasher', () {
    test('generateSalt returns 32-character hex string', () {
      final salt1 = PinHasher.generateSalt();
      final salt2 = PinHasher.generateSalt();
      expect(salt1.length, equals(32));
      expect(salt2.length, equals(32));
      expect(salt1, isNot(equals(salt2)));
      expect(RegExp(r'^[0-9a-f]{32}$').hasMatch(salt1), isTrue);
    });

    test('hashPin produces deterministic 64-character SHA-256 hex string', () {
      const pin = '8392';
      const salt = 'a1b2c3d4e5f60718293a4b5c6d7e8f90';

      final hash1 = PinHasher.hashPin(pin, salt);
      final hash2 = PinHasher.hashPin(pin, salt);

      expect(hash1, equals(hash2));
      expect(hash1.length, equals(64));
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(hash1), isTrue);
    });

    test('verifyPin correctly matches correct PIN and rejects wrong PIN', () {
      const pin = '5821';
      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hashPin(pin, salt);

      expect(
        PinHasher.verifyPin(
          enteredPin: pin,
          salt: salt,
          storedHash: hash,
        ),
        isTrue,
      );

      expect(
        PinHasher.verifyPin(
          enteredPin: '5822',
          salt: salt,
          storedHash: hash,
        ),
        isFalse,
      );
    });
  });
}
