abstract final class VehicleValidators {

  static final RegExp storedPlateRegex = RegExp(r'^\d{5}-\d{3}-\d{2}$');

  static final RegExp vinRegex = RegExp(r'^[A-HJ-NPR-Z0-9]{17}$');

  static final Set<String> validWilayaCodes = Set.unmodifiable(
    List.generate(69, (index) => (index + 1).toString().padLeft(2, '0')),
  );

  static String normalizePlate(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';

    final parts = trimmed.split(RegExp(r'[\s\-]+'));
    if (parts.length == 3) {
      final d1 = parts[0].replaceAll(RegExp(r'\D'), '');
      final d2 = parts[1].replaceAll(RegExp(r'\D'), '');
      final d3 = parts[2].replaceAll(RegExp(r'\D'), '');
      if (d1.isEmpty || d2.isEmpty || d3.isEmpty) {
        return trimmed;
      }
      final part1 = d1.padLeft(5, '0');
      final part2 = d2.padLeft(3, '0');
      final part3 = d3.padLeft(2, '0');
      return '$part1-$part2-$part3';
    }

    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '${digits.substring(0, 5)}-${digits.substring(5, 8)}-'
          '${digits.substring(8, 10)}';
    }

    return trimmed;
  }

  static String formatPlateForDisplay(String plate) {
    final normalized = normalizePlate(plate);
    if (storedPlateRegex.hasMatch(normalized)) {
      return normalized.replaceAll('-', ' ');
    }
    return plate;
  }

  static String? validatePlate(
    String? plate, {
    Set<String>? allowedWilayas,
  }) {
    if (plate == null || plate.trim().isEmpty) {
      return 'Plate number is required';
    }

    final normalized = normalizePlate(plate);
    if (!storedPlateRegex.hasMatch(normalized)) {
      return 'Invalid plate format (expected 12345 116 16)';
    }

    final parts = normalized.split('-');
    if (parts.length != 3) {
      return 'Invalid plate format (expected 12345 116 16)';
    }

    final wilaya = parts[2];
    final wilayas = allowedWilayas ?? validWilayaCodes;
    if (!wilayas.contains(wilaya)) {
      return 'Invalid wilaya code: $wilaya (must be 01-69)';
    }

    final middle = parts[1];
    final category = int.tryParse(middle[0]);
    if (category == null || category < 1 || category > 9) {
      return 'Invalid vehicle category in plate';
    }

    return null;
  }

  static String? validateYear(int? year, {int? currentYear}) {
    if (year == null) {
      return 'Year is required';
    }
    final maxYear = (currentYear ?? DateTime.now().year) + 1;
    if (year < 1980 || year > maxYear) {
      return 'Year must be between 1980 and $maxYear';
    }
    return null;
  }

  static String? validatePolicyExpiry(DateTime? expiry, {DateTime? now}) {
    if (expiry == null) {
      return 'Policy expiry date is required';
    }
    final reference = now ?? DateTime.now();
    if (!expiry.isAfter(reference)) {
      return 'Policy has already expired or expires today';
    }
    return null;
  }

  static String? validateMake(String? make) {
    if (make == null || make.trim().isEmpty) {
      return 'Make is required';
    }
    if (make.trim().length > 50) {
      return 'Make must not exceed 50 characters';
    }
    return null;
  }

  static String? validateModel(String? model) {
    if (model == null || model.trim().isEmpty) {
      return 'Model is required';
    }
    if (model.trim().length > 50) {
      return 'Model must not exceed 50 characters';
    }
    return null;
  }

  static String? validatePolicyNumber(String? policyNumber) {
    if (policyNumber == null || policyNumber.trim().isEmpty) {
      return 'Policy number is required';
    }
    final trimmed = policyNumber.trim();
    if (trimmed.length < 3 || trimmed.length > 30) {
      return 'Policy number must be between 3 and 30 characters';
    }
    return null;
  }

  static String? validateVin(String? vin) {
    if (vin == null || vin.trim().isEmpty) {
      return null;
    }
    final normalized = vin.trim().toUpperCase();
    if (!vinRegex.hasMatch(normalized)) {
      return 'VIN must be 17 characters excluding I, O, Q';
    }
    return null;
  }
}
