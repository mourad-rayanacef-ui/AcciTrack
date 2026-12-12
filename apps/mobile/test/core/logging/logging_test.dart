import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/logging/app_logger.dart';
import 'package:mobile/core/logging/pii_redactor.dart';

void main() {
  group('Logging & PiiRedactor', () {
    test('PiiRedactor redacts Algerian phone numbers', () {
      expect(
        PiiRedactor.redact('Contact driver at 0550123456 now'),
        'Contact driver at [REDACTED_PHONE] now',
      );
      expect(
        PiiRedactor.redact('International format: +213661234567 reported'),
        'International format: [REDACTED_PHONE] reported',
      );
    });

    test('PiiRedactor redacts email addresses', () {
      expect(
        PiiRedactor.redact('User user@example.com logged in'),
        'User [REDACTED_EMAIL] logged in',
      );
    });

    test('PiiRedactor redacts 18-digit national identification numbers', () {
      expect(
        PiiRedactor.redact('NID: 101234567890123456 verified'),
        'NID: [REDACTED_NID] verified',
      );
    });

    test('ConsoleAppLogger logs without throwing', () {
      const logger = ConsoleAppLogger();
      expect(
        () => logger.debug('Test message with 0550112233', {'key': 'val'}),
        returnsNormally,
      );
      expect(() => logger.info('Info message'), returnsNormally);
      expect(
        () => logger.warning('Warning message', Exception('Test error')),
        returnsNormally,
      );
      expect(
        () => logger.error('Error message', Exception('Critical error')),
        returnsNormally,
      );
    });
  });
}
