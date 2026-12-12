import 'dart:convert';

import 'package:mobile/core/utils/dz_phone.dart';
import 'package:mobile/features/claims/domain/form_engine/condition_evaluator.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

final class FormValidationResult {
  const FormValidationResult({
    required this.errors,
    required this.pruned,
  });

  final Map<String, String> errors;
  final PrunedFormPayload pruned;

  bool get isValid => errors.isEmpty;
}

final class FormValidator {
  const FormValidator._();

  static const int maxSketchOrSignatureBytes = 20 * 1024;
  static const int defaultMaxTextLength = 2000;

  static const Set<String> validImpactZones = {
    'front',
    'front_left',
    'front_right',
    'left',
    'right',
    'rear',
    'rear_left',
    'rear_right',
    'roof',
    'undercarriage',
  };

  static final RegExp _dateRegex = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final RegExp _timeRegex = RegExp(r'^(\d{2}):(\d{2})$');
  static final RegExp _dateTimeRegex = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2})(?::(\d{2}))?(?:Z)?$',
  );
  static final RegExp _intStringRegex = RegExp(r'^-?\d+$');

  static FormValidationResult validate({
    required ClaimFormSchema schema,
    required Map<String, dynamic> answers,
    required DateTime now,
    Map<String, List<Map<String, dynamic>>> groups = const {},
    Map<String, List<String>> evidenceSlots = const {},
    Set<String>? validWilayaCodes,
  }) {
    final pruned = ConditionEvaluator.pruneHidden(
      schema: schema,
      answers: answers,
      groups: groups,
      evidenceSlots: evidenceSlots,
    );

    final errors = <String, String>{};
    final wilayas = validWilayaCodes ?? VehicleValidators.validWilayaCodes;

    for (final section in schema.sections) {
      for (final item in section.items) {
        if (!ConditionEvaluator.isVisible(item.visibleIf, answers)) continue;
        if (item.type == FormItemType.infoText) continue;

        if (item.type.isSlot) {
          _validateSlot(
            item,
            pruned.evidenceSlots[item.key] ?? const [],
            errors,
          );
          continue;
        }

        if (item.type == FormItemType.group) {
          _validateGroup(
            item,
            pruned.groups[item.key] ?? const [],
            errors,
            wilayas,
            now,
          );
          continue;
        }

        final err = validateField(
          item,
          pruned.answers[item.key],
          validWilayaCodes: wilayas,
          now: now,
        );
        if (err != null) {
          errors[item.key] = err;
        }
      }
    }

    return FormValidationResult(errors: errors, pruned: pruned);
  }

  static Map<String, String> validateStep({
    required int step,
    required ClaimFormSchema schema,
    required Map<String, dynamic> answers,
    required DateTime now,
    Map<String, List<Map<String, dynamic>>> groups = const {},
    Map<String, List<String>> evidenceSlots = const {},
    Set<String>? validWilayaCodes,
  }) {
    final section = schema.sectionForStep(step);
    if (section == null) return const {};

    final errors = <String, String>{};
    final wilayas = validWilayaCodes ?? VehicleValidators.validWilayaCodes;

    for (final item in section.items) {
      if (!ConditionEvaluator.isVisible(item.visibleIf, answers)) continue;
      if (item.type == FormItemType.infoText) continue;
      if (item.type.isSlot) {
        if (step == 9 || section.key == 'evidence') {
          _validateSlot(item, evidenceSlots[item.key] ?? const [], errors);
        }
        continue;
      }

      if (item.type == FormItemType.group) {
        _validateGroup(
          item,
          groups[item.key] ?? const [],
          errors,
          wilayas,
          now,
        );
        continue;
      }

      final err = validateField(
        item,
        answers[item.key],
        validWilayaCodes: wilayas,
        now: now,
      );
      if (err != null) {
        errors[item.key] = err;
      }
    }

    if (step == 9 || section.key == 'evidence') {
      for (final slot in schema.allEvidenceSlots()) {
        if (!ConditionEvaluator.isVisible(slot.visibleIf, answers)) continue;
        _validateSlot(slot, evidenceSlots[slot.key] ?? const [], errors);
      }
    }

    return errors;
  }

  static Map<int, Map<String, String>> validateAllSteps({
    required ClaimFormSchema schema,
    required Map<String, dynamic> answers,
    required DateTime now,
    Map<String, List<Map<String, dynamic>>> groups = const {},
    Map<String, List<String>> evidenceSlots = const {},
    Set<String>? validWilayaCodes,
  }) {
    final failures = <int, Map<String, String>>{};
    for (final section in schema.sections) {
      final stepErrors = validateStep(
        step: section.step,
        schema: schema,
        answers: answers,
        groups: groups,
        evidenceSlots: evidenceSlots,
        validWilayaCodes: validWilayaCodes,
        now: now,
      );
      if (stepErrors.isNotEmpty) {
        failures[section.step] = stepErrors;
      }
    }
    return failures;
  }

  static String? validateField(
    FormItem item,
    Object? value, {
    required DateTime now,
    Set<String>? validWilayaCodes,
  }) {
    if (_isMissing(item.type, value)) {
      return item.required ? 'required' : null;
    }

    final wilayas = validWilayaCodes ?? VehicleValidators.validWilayaCodes;
    final rules = item.validation;

    if (item.type == FormItemType.boolean) {
      if (value is! bool) return 'invalid_option';
      if ((rules.mustBeTrue || item.systemText != null) && !value) {
        return 'required';
      }
      return null;
    }

    if (value is String) {
      if (rules.minLength != null && value.trim().length < rules.minLength!) {
        return 'min_length';
      }
      final effectiveMaxLen = rules.maxLength ??
          ((item.type == FormItemType.text ||
                  item.type == FormItemType.textarea)
              ? defaultMaxTextLength
              : null);
      if (effectiveMaxLen != null && value.length > effectiveMaxLen) {
        return 'max_length';
      }
      if (rules.pattern != null && rules.pattern!.isNotEmpty) {
        if (!RegExp(rules.pattern!).hasMatch(value)) {
          return 'pattern';
        }
      }
    }

    switch (item.type) {
      case FormItemType.integer:
        final parsed = _parseIntStrict(value);
        if (parsed == null) return 'invalid_integer';
        if (rules.min != null && parsed < rules.min!) return 'min_value';
        if (rules.max != null && parsed > rules.max!) return 'max_value';
        return null;

      case FormItemType.phone:
        if (value is! String || !DzPhone.isValid(value)) {
          return 'invalid_phone';
        }
        return null;

      case FormItemType.plate:
        if (value is! String) return 'invalid_plate';
        return _validatePlateCode(value, wilayas);

      case FormItemType.date:
        if (value is! String) return 'invalid_date';
        return _validateDateOrDateTime(
          value,
          isDateTime: false,
          rules: rules,
          now: now,
        );

      case FormItemType.time:
        if (value is! String) return 'invalid_time';
        return _validateTime(value);

      case FormItemType.datetime:
        if (value is! String) return 'invalid_datetime';
        return _validateDateOrDateTime(
          value,
          isDateTime: true,
          rules: rules,
          now: now,
        );

      case FormItemType.singleSelect:
        final strVal = value.toString();
        if (item.optionsFrom == 'wilayas') {
          return wilayas.contains(strVal) ? null : 'invalid_wilaya';
        }
        if (item.options.isNotEmpty) {
          final allowed = item.options.map((o) => o.value).toSet();
          if (!allowed.contains(strVal)) return 'invalid_option';
        }
        return null;

      case FormItemType.multiSelect:
        if (value is! List) return 'invalid_option';
        final allowed = item.options.map((o) => o.value).toSet();
        for (final entry in value) {
          if (entry is! String) return 'invalid_option';
          if (allowed.isNotEmpty && !allowed.contains(entry)) {
            return 'invalid_option';
          }
        }
        if (rules.min != null && value.length < rules.min!) {
          return 'min_value';
        }
        if (rules.max != null && value.length > rules.max!) {
          return 'max_value';
        }
        return null;

      case FormItemType.location:
        if (value is! Map) return 'invalid_location';
        final lat = value['lat'];
        final lng = value['lng'];
        if (lat is! num || lng is! num || lat.isNaN || lng.isNaN) {
          return 'invalid_location';
        }
        if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
          return 'invalid_location';
        }
        return null;

      case FormItemType.impactPoint:
        if (value is! Map) return 'invalid_impact_point';
        final zone = value['zone']?.toString() ?? '';
        if (!validImpactZones.contains(zone)) {
          return 'invalid_impact_point';
        }
        return null;

      case FormItemType.sketch:
        if (value is! Map) return 'invalid_sketch';
        if (_jsonByteLength(value) > maxSketchOrSignatureBytes) {
          return 'payload_too_large';
        }
        return null;

      case FormItemType.signature:
        if (value == null || (value is! List && value is! Map)) {
          return 'invalid_signature';
        }
        if (_jsonByteLength(value) > maxSketchOrSignatureBytes) {
          return 'payload_too_large';
        }
        return null;

      case FormItemType.text:
      case FormItemType.textarea:
      case FormItemType.boolean:
      case FormItemType.vehicleRef:
      case FormItemType.photoSlot:
      case FormItemType.documentSlot:
      case FormItemType.group:
      case FormItemType.infoText:
        return null;
    }
  }

  static void _validateGroup(
    FormItem groupItem,
    List<Map<String, dynamic>> entries,
    Map<String, String> errors,
    Set<String> validWilayas,
    DateTime now,
  ) {
    final minEntries = groupItem.min ?? 0;
    final maxEntries = groupItem.max;

    if (entries.length < minEntries) {
      errors[groupItem.key] = 'group_min';
    } else if (maxEntries != null && entries.length > maxEntries) {
      errors[groupItem.key] = 'group_max';
    }

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      for (final sub in groupItem.items) {
        if (sub.type == FormItemType.infoText) continue;
        if (!ConditionEvaluator.isVisible(sub.visibleIf, entry)) continue;
        final err = validateField(
          sub,
          entry[sub.key],
          validWilayaCodes: validWilayas,
          now: now,
        );
        if (err != null) {
          errors['${groupItem.key}.$i.${sub.key}'] = err;
          errors[groupItem.key] ??= 'group_incomplete';
        }
      }
    }
  }

  static void _validateSlot(
    FormItem slot,
    List<String> attachedIds,
    Map<String, String> errors,
  ) {
    final minCount = slot.min ?? (slot.required ? 1 : 0);
    final maxCount = slot.max;
    if (attachedIds.length < minCount) {
      errors[slot.key] = 'evidence_min';
    } else if (maxCount != null && attachedIds.length > maxCount) {
      errors[slot.key] = 'evidence_max';
    }
  }

  static String? _validatePlateCode(String raw, Set<String> wilayas) {
    final normalized = VehicleValidators.normalizePlate(raw);
    if (!VehicleValidators.storedPlateRegex.hasMatch(normalized)) {
      return 'invalid_plate';
    }
    final parts = normalized.split('-');
    final category = int.tryParse(parts[1][0]);
    if (category == null || category < 1 || category > 9) {
      return 'invalid_plate';
    }
    if (!wilayas.contains(parts[2])) {
      return 'invalid_wilaya';
    }
    return null;
  }

  static String? _validateTime(String raw) {
    final match = _timeRegex.firstMatch(raw.trim());
    if (match == null) return 'invalid_time';
    final hh = int.parse(match.group(1)!);
    final mm = int.parse(match.group(2)!);
    if (hh < 0 || hh > 23 || mm < 0 || mm > 59) return 'invalid_time';
    return null;
  }

  static String? _validateDateOrDateTime(
    String raw, {
    required bool isDateTime,
    required FieldValidation rules,
    required DateTime now,
  }) {
    final trimmed = raw.trim();
    final DateTime parsedUtc;

    if (!isDateTime) {
      final match = _dateRegex.firstMatch(trimmed);
      if (match == null) return 'invalid_date';
      final y = int.parse(match.group(1)!);
      final m = int.parse(match.group(2)!);
      final d = int.parse(match.group(3)!);
      final strict = _strictUtcDate(y, m, d);
      if (strict == null) return 'invalid_date';
      parsedUtc = strict;
    } else {
      final match = _dateTimeRegex.firstMatch(trimmed);
      if (match == null) return 'invalid_datetime';
      final y = int.parse(match.group(1)!);
      final m = int.parse(match.group(2)!);
      final d = int.parse(match.group(3)!);
      final hh = int.parse(match.group(4)!);
      final mm = int.parse(match.group(5)!);
      final ss = match.group(6) != null ? int.parse(match.group(6)!) : 0;
      if (hh > 23 || mm > 59 || ss > 59) return 'invalid_datetime';
      final strict = _strictUtcDate(y, m, d);
      if (strict == null) return 'invalid_datetime';
      parsedUtc = DateTime.utc(y, m, d, hh, mm, ss);
    }

    final nowUtc = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
      now.second,
    );

    if (rules.notAfter == 'now') {
      final limit = isDateTime
          ? nowUtc.add(const Duration(minutes: 1))
          : DateTime.utc(now.year, now.month, now.day, 23, 59, 59);
      if (parsedUtc.isAfter(limit)) return 'date_in_future';
    }

    if (rules.notBefore == 'now-1h') {
      final limit = nowUtc.subtract(const Duration(hours: 1, minutes: 5));
      if (parsedUtc.isBefore(limit)) return 'date_too_early';
    } else if (rules.notBefore == 'now') {
      final limit = isDateTime
          ? nowUtc.subtract(const Duration(minutes: 1))
          : DateTime.utc(now.year, now.month, now.day);
      if (parsedUtc.isBefore(limit)) return 'date_too_early';
    }

    return null;
  }

  static DateTime? _strictUtcDate(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final dt = DateTime.utc(year, month, day);
    if (dt.year != year || dt.month != month || dt.day != day) return null;
    return dt;
  }

  static int? _parseIntStrict(Object? value) {
    if (value is int) return value;
    if (value is double) {
      if (value.isNaN || value.isInfinite || value % 1 != 0) return null;
      return value.toInt();
    }
    if (value is String) {
      final trimmed = value.trim();
      if (!_intStringRegex.hasMatch(trimmed)) return null;
      return int.tryParse(trimmed);
    }
    return null;
  }

  static bool _isMissing(FormItemType type, Object? value) {
    if (value == null) return true;
    if (value is String) return value.trim().isEmpty;
    if (value is List) return value.isEmpty;
    if (value is Map) {
      if (value.isEmpty) return true;
      if (type == FormItemType.location) {
        return value['lat'] == null || value['lng'] == null;
      }
      if (type == FormItemType.impactPoint) {
        return value['zone'] == null || value['zone'].toString().trim().isEmpty;
      }
      if (type == FormItemType.signature) {
        final strokes = value['strokes'];
        return strokes is! List || strokes.isEmpty;
      }
    }
    return false;
  }

  static int _jsonByteLength(Object value) =>
      utf8.encode(jsonEncode(value)).length;
}
