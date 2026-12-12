import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

class PinHasher {
  const PinHasher._();

  static String generateSalt([Random? random]) {
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static String hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin:$salt');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static bool verifyPin({
    required String enteredPin,
    required String salt,
    required String storedHash,
  }) {
    final computedHash = hashPin(enteredPin, salt);
    if (computedHash.length != storedHash.length) return false;

    var result = 0;
    for (var i = 0; i < computedHash.length; i++) {
      result |= computedHash.codeUnitAt(i) ^ storedHash.codeUnitAt(i);
    }
    return result == 0;
  }
}
