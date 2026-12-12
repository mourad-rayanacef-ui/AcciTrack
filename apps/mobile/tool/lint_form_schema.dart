import 'dart:convert';
import 'dart:io';

const _allowedItemTypes = {
  'text',
  'textarea',
  'integer',
  'date',
  'time',
  'datetime',
  'boolean',
  'singleSelect',
  'multiSelect',
  'phone',
  'plate',
  'location',
  'vehicleRef',
  'photoSlot',
  'documentSlot',
  'group',
  'impactPoint',
  'sketch',
  'signature',
  'infoText',
};

const _allowedConditionOps = {
  'eq',
  'ne',
  'in',
  'notIn',
  'gt',
  'gte',
  'lt',
  'lte',
  'isEmpty',
  'notEmpty',
};

const _allowedDefaultSources = {
  'scene.capturedAt',
  'scene.location',
  'user.displayName',
  'user.phone',
  'vehicle.primary',
  'vehicle.insurerName',
  'vehicle.policyNumber',
  'vehicle.policyExpiry',
};

const _allowedStatuses = {'draft', 'published', 'deprecated'};

/// Validates a claim form schema JSON file (`assets/forms/claim_form.v1.json`).
void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln(
      'Usage: dart run tool/lint_form_schema.dart <path-to-schema.json>',
    );
    exit(1);
  }

  final schemaPath = args.first;
  final file = File(schemaPath);
  if (!file.existsSync()) {
    stderr.writeln('Error: schema file not found at $schemaPath');
    exit(1);
  }

  dynamic rawJson;
  try {
    rawJson = jsonDecode(file.readAsStringSync());
  } catch (e) {
    stderr.writeln('Error parsing JSON in $schemaPath: $e');
    exit(1);
  }

  if (rawJson is! Map<String, dynamic>) {
    stderr.writeln('Error: root of schema must be a JSON object');
    exit(1);
  }

  final errors = lintClaimFormSchema(rawJson);
  if (errors.isNotEmpty) {
    stderr.writeln('Schema validation failed with ${errors.length} errors:');
    for (final err in errors) {
      stderr.writeln('  - $err');
    }
    exit(1);
  }

  final sectionCount = (rawJson['sections'] as List).length;
  stdout.writeln(
    'lint_form_schema: valid claim form schema '
    '(${rawJson['schemaId']} v${rawJson['version']}) '
    'with $sectionCount sections.',
  );
  exit(0);
}

List<String> lintClaimFormSchema(Map<String, dynamic> rawJson) {
  final errors = <String>[];

  final schemaId = rawJson['schemaId'];
  if (schemaId is! String || schemaId.trim().isEmpty) {
    errors.add('Missing or empty "schemaId" string');
  }

  final version = rawJson['version'];
  if (version is! int || version <= 0) {
    errors.add('"version" must be a positive integer');
  }

  final status = rawJson['status'];
  if (status is! String || !_allowedStatuses.contains(status)) {
    errors.add('"status" must be one of $_allowedStatuses');
  }

  final acceptedUntil = rawJson['acceptedUntil'];
  if (acceptedUntil != null &&
      (acceptedUntil is! String || DateTime.tryParse(acceptedUntil) == null)) {
    errors.add('"acceptedUntil" must be null or a valid ISO-8601 date string');
  }

  final sections = rawJson['sections'];
  if (sections is! List || sections.isEmpty) {
    errors.add('Schema must have a non-empty "sections" array');
    return errors;
  }

  final seenSteps = <int>{};
  final seenKeys = <String>{};

  for (var sIdx = 0; sIdx < sections.length; sIdx++) {
    final section = sections[sIdx];
    if (section is! Map<String, dynamic>) {
      errors.add('Section index $sIdx must be an object');
      continue;
    }

    final key = section['key'];
    final step = section['step'];
    if (key is! String || key.trim().isEmpty) {
      errors.add('Section index $sIdx is missing a valid "key" string');
    }
    if (step is! int || step <= 0) {
      errors.add('Section "$key" is missing a positive integer "step"');
    } else if (!seenSteps.add(step)) {
      errors.add('Duplicate section step number: $step');
    }

    if (!_hasNonEmptyLocaleText(section['title'])) {
      errors.add('Section "$key" must have a localized "title"');
    }

    final items = section['items'];
    if (items is! List || items.isEmpty) {
      errors.add('Section "$key" must have a non-empty "items" array');
      continue;
    }

    for (var iIdx = 0; iIdx < items.length; iIdx++) {
      final item = items[iIdx];
      if (item is! Map<String, dynamic>) {
        errors.add('Section "$key" item $iIdx must be an object');
        continue;
      }
      _lintItem(
        item,
        sectionKey: key?.toString() ?? '$sIdx',
        seenKeys: seenKeys,
        errors: errors,
      );
    }
  }

  return errors;
}

void _lintItem(
  Map<String, dynamic> item, {
  required String sectionKey,
  required Set<String> seenKeys,
  required List<String> errors,
  bool isSubItem = false,
}) {
  final itemKey = item['key'];
  if (itemKey is! String || itemKey.trim().isEmpty) {
    errors.add('Item in section "$sectionKey" is missing a "key"');
    return;
  }
  if (!isSubItem && !seenKeys.add(itemKey)) {
    errors.add('Duplicate item key "$itemKey"');
  }

  final itemType = item['type'];
  if (itemType is! String || !_allowedItemTypes.contains(itemType)) {
    errors.add('Item "$itemKey" has unsupported type "$itemType"');
    return;
  }

  final defaultFrom = item['defaultFrom'];
  if (defaultFrom != null &&
      (defaultFrom is! String ||
          !_allowedDefaultSources.contains(defaultFrom))) {
    errors.add('Item "$itemKey" has invalid defaultFrom "$defaultFrom"');
  }

  final Object? visibleIf = item['visibleIf'];
  if (visibleIf != null) {
    _lintVisibleIf(visibleIf, itemKey, errors);
  }

  final validation = item['validation'];
  if (validation is Map) {
    final minLen = validation['minLength'];
    final maxLen = validation['maxLength'];
    if (minLen is int && maxLen is int && minLen > maxLen) {
      errors.add('Item "$itemKey" has minLength > maxLength');
    }
    final minVal = validation['min'];
    final maxVal = validation['max'];
    if (minVal is int && maxVal is int && minVal > maxVal) {
      errors.add('Item "$itemKey" has validation.min > validation.max');
    }
  }

  if (itemType == 'photoSlot' || itemType == 'documentSlot') {
    if (item['source'] != 'camera_only') {
      errors.add('Slot "$itemKey" must specify source="camera_only"');
    }
    final min = item['min'];
    final max = item['max'];
    if (min is int && max is int && min > max) {
      errors.add('Slot "$itemKey" has min > max');
    }
  }

  if (itemType == 'singleSelect' || itemType == 'multiSelect') {
    final options = item['options'];
    final optionsFrom = item['optionsFrom'];
    if ((options is! List || options.isEmpty) && optionsFrom != 'wilayas') {
      errors.add(
        'Select "$itemKey" must have non-empty "options" '
        'or optionsFrom="wilayas"',
      );
    }
  }

  if (itemType == 'group') {
    final min = item['min'];
    final max = item['max'];
    if (min is int && max is int && min > max) {
      errors.add('Group "$itemKey" has min > max');
    }
    final subItems = item['items'];
    if (subItems is! List || subItems.isEmpty) {
      errors.add('Group "$itemKey" must define a non-empty "items" array');
    } else {
      final subKeys = <String>{};
      for (final sub in subItems) {
        if (sub is! Map<String, dynamic>) {
          errors.add('Group "$itemKey" contains non-object sub-item');
          continue;
        }
        final subKey = sub['key']?.toString() ?? '';
        if (!subKeys.add(subKey)) {
          errors.add('Duplicate sub-key "$subKey" in group "$itemKey"');
        }
        _lintItem(
          sub,
          sectionKey: '$sectionKey.$itemKey',
          seenKeys: seenKeys,
          errors: errors,
          isSubItem: true,
        );
      }
    }
  }
}

void _lintVisibleIf(Object raw, String itemKey, List<String> errors) {
  if (raw is! Map) {
    errors.add('Item "$itemKey" visibleIf must be an object');
    return;
  }
  for (final groupKey in ['all', 'any']) {
    final group = raw[groupKey];
    if (group == null) continue;
    if (group is! List) {
      errors.add('Item "$itemKey" visibleIf.$groupKey must be a list');
      continue;
    }
    for (final rule in group) {
      if (rule is! Map) {
        errors.add(
          'Item "$itemKey" visibleIf.$groupKey rule must be an object',
        );
        continue;
      }
      final field = rule['field'];
      final op = rule['op'];
      if (field is! String || field.isEmpty) {
        errors.add('Item "$itemKey" condition missing "field"');
      }
      if (op is! String || !_allowedConditionOps.contains(op)) {
        errors.add('Item "$itemKey" has unsupported condition op "$op"');
      }
    }
  }
}

bool _hasNonEmptyLocaleText(Object? raw) {
  if (raw is String) return raw.trim().isNotEmpty;
  if (raw is Map) {
    return raw.values.any((v) => v is String && v.trim().isNotEmpty);
  }
  return false;
}
