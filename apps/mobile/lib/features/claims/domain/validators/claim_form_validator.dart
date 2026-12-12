import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/form_engine/condition_evaluator.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/form_engine/form_validator.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

final class ClaimFormValidator {
  const ClaimFormValidator._();

  static bool isItemVisible(
    Map<String, dynamic> item,
    Map<String, dynamic> answers,
  ) {
    return ConditionEvaluator.isRawVisible(item['visibleIf'], answers);
  }

  static Map<String, String> validateStep(
    int step,
    Map<String, dynamic> schema,
    ClaimDraft draft, {
    Set<String>? validWilayaCodes,
    DateTime? now,
  }) {
    final parsedSchema = ClaimFormSchema.fromJson(schema);
    final clockNow = now ?? const SystemClock().now();
    final answers = Map<String, dynamic>.from(draft.answers);

    if (step == 11) {
      answers['declaration_accepted'] = draft.declarationAccepted;
      if (draft.signatureData != null) {
        answers['signature'] = draft.signatureData;
      } else if (draft.signatureStrokes.isNotEmpty) {
        answers['signature'] = draft.signatureStrokes;
      } else {
        answers.remove('signature');
      }
    }

    final rawErrors = FormValidator.validateStep(
      step: step,
      schema: parsedSchema,
      answers: answers,
      groups: draft.groups,
      evidenceSlots: draft.evidenceSlots,
      validWilayaCodes: validWilayaCodes ?? VehicleValidators.validWilayaCodes,
      now: clockNow,
    );

    final mapped = <String, String>{};
    for (final entry in rawErrors.entries) {
      final outKey = (step == 11 && entry.key == 'declaration_accepted')
          ? 'declaration'
          : entry.key;
      mapped[outKey] = messageForCode(entry.value);
    }
    return mapped;
  }

  static Map<int, Map<String, String>> validateAllSteps(
    Map<String, dynamic> schema,
    ClaimDraft draft, {
    Set<String>? validWilayaCodes,
    DateTime? now,
  }) {
    final parsedSchema = ClaimFormSchema.fromJson(schema);
    final failures = <int, Map<String, String>>{};
    final clockNow = now ?? const SystemClock().now();

    for (final section in parsedSchema.sections) {
      final stepErrors = validateStep(
        section.step,
        schema,
        draft,
        validWilayaCodes: validWilayaCodes,
        now: clockNow,
      );
      if (stepErrors.isNotEmpty) {
        failures[section.step] = stepErrors;
      }
    }
    return failures;
  }

  static String? validateField(
    Map<String, dynamic> item,
    dynamic value, {
    Set<String>? validWilayaCodes,
    DateTime? now,
  }) {
    final parsedItem = FormItem.fromJson(item);
    final code = FormValidator.validateField(
      parsedItem,
      value,
      validWilayaCodes: validWilayaCodes,
      now: now ?? const SystemClock().now(),
    );
    return code == null ? null : messageForCode(code);
  }

  static String messageForCode(String code) {
    return switch (code) {
      'required' => 'Required',
      'min_length' => 'Too short',
      'max_length' => 'Exceeds maximum length',
      'pattern' => 'Invalid format',
      'invalid_integer' => 'Enter a valid whole number',
      'min_value' => 'Value is below minimum',
      'max_value' => 'Value exceeds maximum',
      'invalid_phone' =>
        'Enter a valid Algerian mobile number (e.g. 0550123456)',
      'invalid_plate' => 'Invalid plate format (expected 12345 116 16)',
      'invalid_wilaya' => 'Select a valid wilaya code',
      'invalid_date' => 'Enter valid date (YYYY-MM-DD)',
      'invalid_time' => 'Enter valid time (HH:MM)',
      'invalid_datetime' => 'Enter valid date & time (YYYY-MM-DD HH:MM)',
      'date_in_future' => 'Cannot be in the future',
      'date_too_early' => 'Date is too early',
      'invalid_option' => 'Select a valid option',
      'invalid_location' => 'Select a valid location on the map',
      'invalid_impact_point' => 'Select an impact point',
      'invalid_sketch' => 'Invalid sketch data',
      'invalid_signature' => 'Signature required',
      'payload_too_large' => 'Exceeds 20 KB size limit',
      'group_min' => 'Add at least the minimum required entries',
      'group_max' => 'Too many entries',
      'group_incomplete' => 'Please complete all required fields',
      'evidence_min' => 'Required photos missing',
      'evidence_max' => 'Too many photos in this slot',
      _ => code,
    };
  }
}
