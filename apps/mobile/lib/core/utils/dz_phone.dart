final class DzPhone {
  const DzPhone._();

  static final RegExp _dzMobileRegex = RegExp(
    r'^(?:0|\+213)(5|6|7)\d{8}$',
  );

  static String clean(String input) {
    return input.replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
  }

  static bool isValid(String input) {
    final cleaned = clean(input);
    return _dzMobileRegex.hasMatch(cleaned);
  }

  static String? normalize(String input) {
    final cleaned = clean(input);
    if (!isValid(cleaned)) return null;

    if (cleaned.startsWith('0')) {
      return '+213${cleaned.substring(1)}';
    } else if (cleaned.startsWith('+213')) {
      return cleaned;
    }
    return null;
  }

  static String format(String input) {
    final normalized = normalize(input);
    if (normalized == null || normalized.length != 13) return input;

    final country = normalized.substring(0, 4);
    final prefix = normalized.substring(4, 7);
    final p1 = normalized.substring(7, 9);
    final p2 = normalized.substring(9, 11);
    final p3 = normalized.substring(11, 13);
    return '$country $prefix $p1 $p2 $p3';
  }
}
