class PinValidator {
  const PinValidator._();

  static const Set<String> _trivialPins = {

    '0000', '1111', '2222', '3333', '4444',
    '5555', '6666', '7777', '8888', '9999',

    '0123', '1234', '2345', '3456', '4567', '5678', '6789',

    '9876', '8765', '7654', '6543', '5432', '4321', '3210',

    '1212', '1313', '2580', '0852',
  };

  static bool isValidFormat(String pin) {
    return RegExp(r'^\d{4}$').hasMatch(pin);
  }

  static bool isTrivial(String pin) {
    if (!isValidFormat(pin)) return false;
    return _trivialPins.contains(pin);
  }

  static String? validate(String pin) {
    if (!isValidFormat(pin)) return 'invalid_format';
    if (isTrivial(pin)) return 'trivial_pin';
    return null;
  }
}
