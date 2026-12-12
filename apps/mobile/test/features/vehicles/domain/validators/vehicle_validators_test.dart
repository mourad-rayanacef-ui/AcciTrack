import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

void main() {
  group('VehicleValidators.normalizePlate', () {
    test('normalizes space-separated plate', () {
      expect(
        VehicleValidators.normalizePlate('12345 116 16'),
        equals('12345-116-16'),
      );
    });

    test('normalizes raw 10-digit plate', () {
      expect(
        VehicleValidators.normalizePlate('1234511616'),
        equals('12345-116-16'),
      );
    });

    test('normalizes short part-1 with padding', () {
      expect(
        VehicleValidators.normalizePlate('42 116 16'),
        equals('00042-116-16'),
      );
    });

    test('keeps already normalized plate', () {
      expect(
        VehicleValidators.normalizePlate('12345-116-16'),
        equals('12345-116-16'),
      );
    });
  });

  group('VehicleValidators.formatPlateForDisplay', () {
    test('formats normalized plate with spaces', () {
      expect(
        VehicleValidators.formatPlateForDisplay('12345-116-16'),
        equals('12345 116 16'),
      );
    });
  });

  group('VehicleValidators.validatePlate', () {
    test('validates correct Algerian plate', () {
      expect(VehicleValidators.validatePlate('12345 116 16'), isNull);
      expect(VehicleValidators.validatePlate('12345-116-16'), isNull);
      expect(VehicleValidators.validatePlate('00001 220 01'), isNull);
      expect(VehicleValidators.validatePlate('99999 321 69'), isNull);
    });

    test('rejects empty or null plate', () {
      expect(VehicleValidators.validatePlate(null), isNotNull);
      expect(VehicleValidators.validatePlate('   '), isNotNull);
    });

    test('rejects invalid format', () {
      expect(VehicleValidators.validatePlate('ABC 123'), isNotNull);
      expect(VehicleValidators.validatePlate('12345-12'), isNotNull);
    });

    test('rejects invalid wilaya code', () {
      expect(VehicleValidators.validatePlate('12345-116-00'), isNotNull);
      expect(VehicleValidators.validatePlate('12345-116-70'), isNotNull);
      expect(VehicleValidators.validatePlate('12345-116-99'), isNotNull);
    });

    test('rejects invalid vehicle category 0', () {
      expect(VehicleValidators.validatePlate('12345-016-16'), isNotNull);
    });
  });

  group('VehicleValidators.validateYear', () {
    const currentYear = 2026;

    test('accepts years within [1980, currentYear + 1]', () {
      expect(
        VehicleValidators.validateYear(1980, currentYear: currentYear),
        isNull,
      );
      expect(
        VehicleValidators.validateYear(2020, currentYear: currentYear),
        isNull,
      );
      expect(
        VehicleValidators.validateYear(2026, currentYear: currentYear),
        isNull,
      );
      expect(
        VehicleValidators.validateYear(2027, currentYear: currentYear),
        isNull,
      );
    });

    test('rejects year < 1980 or > currentYear + 1', () {
      expect(
        VehicleValidators.validateYear(1979, currentYear: currentYear),
        isNotNull,
      );
      expect(
        VehicleValidators.validateYear(2028, currentYear: currentYear),
        isNotNull,
      );
    });

    test('rejects null year', () {
      expect(
        VehicleValidators.validateYear(null, currentYear: currentYear),
        isNotNull,
      );
    });
  });

  group('VehicleValidators.validatePolicyExpiry', () {
    final now = DateTime(2026, 6, 15);

    test('accepts date strictly in future', () {
      expect(
        VehicleValidators.validatePolicyExpiry(
          DateTime(2026, 6, 16),
          now: now,
        ),
        isNull,
      );
      expect(
        VehicleValidators.validatePolicyExpiry(
          DateTime(2027),
          now: now,
        ),
        isNull,
      );
    });

    test('rejects date in past or today', () {
      expect(
        VehicleValidators.validatePolicyExpiry(
          DateTime(2026, 6, 14),
          now: now,
        ),
        isNotNull,
      );
      expect(
        VehicleValidators.validatePolicyExpiry(
          DateTime(2026, 6, 15),
          now: now,
        ),
        isNotNull,
      );
      expect(
        VehicleValidators.validatePolicyExpiry(
          DateTime(2025, 12, 31),
          now: now,
        ),
        isNotNull,
      );
    });

    test('rejects null expiry', () {
      expect(VehicleValidators.validatePolicyExpiry(null, now: now), isNotNull);
    });
  });

  group('VehicleValidators.validateVin', () {
    test('accepts null or empty VIN as optional', () {
      expect(VehicleValidators.validateVin(null), isNull);
      expect(VehicleValidators.validateVin(''), isNull);
      expect(VehicleValidators.validateVin('   '), isNull);
    });

    test('accepts valid 17-char VIN without I, O, Q', () {
      expect(
        VehicleValidators.validateVin('1HGCR2F83HA123456'),
        isNull,
      );
    });

    test('rejects VIN with letters I, O, or Q', () {
      expect(
        VehicleValidators.validateVin('1HGCR2F83IA123456'),
        isNotNull,
      );
      expect(
        VehicleValidators.validateVin('1HGCR2F83OA123456'),
        isNotNull,
      );
      expect(
        VehicleValidators.validateVin('1HGCR2F83QA123456'),
        isNotNull,
      );
    });

    test('rejects VIN with incorrect length', () {
      expect(VehicleValidators.validateVin('123456'), isNotNull);
      expect(
        VehicleValidators.validateVin('1HGCR2F83HA1234567890'),
        isNotNull,
      );
    });
  });
}
