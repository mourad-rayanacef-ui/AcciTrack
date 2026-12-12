abstract final class PiiRedactor {
  static final _dzPhoneRegex = RegExp(
    r'(\+?213|0)[567][0-9]{8}',
    caseSensitive: false,
  );
  static final _emailRegex = RegExp(
    r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
  );
  static final _nationalIdRegex = RegExp(r'\b[0-9]{18}\b');

  static String redact(String input) {
    var result = input;
    result = result.replaceAllMapped(
      _dzPhoneRegex,
      (match) => '[REDACTED_PHONE]',
    );
    result = result.replaceAllMapped(
      _emailRegex,
      (match) => '[REDACTED_EMAIL]',
    );
    result = result.replaceAllMapped(
      _nationalIdRegex,
      (match) => '[REDACTED_NID]',
    );
    return result;
  }
}
