import 'package:equatable/equatable.dart';

enum FormItemType {
  text('text'),
  textarea('textarea'),
  integer('integer'),
  date('date'),
  time('time'),
  datetime('datetime'),
  boolean('boolean'),
  singleSelect('singleSelect'),
  multiSelect('multiSelect'),
  phone('phone'),
  plate('plate'),
  location('location'),
  vehicleRef('vehicleRef'),
  photoSlot('photoSlot'),
  documentSlot('documentSlot'),
  group('group'),
  impactPoint('impactPoint'),
  sketch('sketch'),
  signature('signature'),
  infoText('infoText');

  const FormItemType(this.value);
  final String value;

  static FormItemType? tryParse(String? raw) {
    for (final t in values) {
      if (t.value == raw) return t;
    }
    return null;
  }

  bool get isSlot => this == photoSlot || this == documentSlot;
}

abstract final class FormDefaultSources {
  static const Set<String> allowed = {
    'scene.capturedAt',
    'scene.location',
    'user.displayName',
    'user.phone',
    'vehicle.primary',
    'vehicle.insurerName',
    'vehicle.policyNumber',
    'vehicle.policyExpiry',
  };
}

enum ConditionOperator {
  eq('eq'),
  ne('ne'),
  inList('in'),
  notIn('notIn'),
  gt('gt'),
  gte('gte'),
  lt('lt'),
  lte('lte'),
  isEmpty('isEmpty'),
  notEmpty('notEmpty');

  const ConditionOperator(this.value);
  final String value;

  static ConditionOperator? tryParse(String? raw) {
    for (final op in values) {
      if (op.value == raw) return op;
    }
    return null;
  }
}

typedef MissingLocaleLogger = void Function(
  String contextKey,
  String requestedLocale,
  String fallbackLocale,
);

final class LocalizedText extends Equatable {
  const LocalizedText(this.values);

  factory LocalizedText.fromJson(Object? raw) {
    if (raw is Map) {
      final out = <String, String>{};
      for (final entry in raw.entries) {
        final k = entry.key?.toString();
        final v = entry.value?.toString();
        if (k != null && v != null && v.trim().isNotEmpty) {
          out[k] = v;
        }
      }
      return LocalizedText(Map.unmodifiable(out));
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return LocalizedText({'en': raw});
    }
    return const LocalizedText({});
  }

  final Map<String, String> values;

  static final Set<String> _loggedFallbacks = <String>{};

  static void resetFallbackLog() => _loggedFallbacks.clear();

  String resolve(
    String localeCode, {
    String? contextKey,
    MissingLocaleLogger? onFallback,
  }) {
    final direct = values[localeCode];
    if (direct != null && direct.trim().isNotEmpty) return direct;

    const fallbackOrder = ['fr', 'en', 'ar'];
    for (final candidate in fallbackOrder) {
      final v = values[candidate];
      if (v != null && v.trim().isNotEmpty) {
        if (contextKey != null && onFallback != null) {
          final logKey = '$contextKey:$localeCode';
          if (_loggedFallbacks.add(logKey)) {
            onFallback(contextKey, localeCode, candidate);
          }
        }
        return v;
      }
    }
    return '';
  }

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(values);

  @override
  List<Object?> get props => [values];
}

final class ConditionRule extends Equatable {
  const ConditionRule({
    required this.field,
    required this.op,
    this.value,
  });

  factory ConditionRule.fromJson(Map<String, dynamic> json) {
    return ConditionRule(
      field: json['field']?.toString() ?? '',
      op: json['op']?.toString() ?? 'eq',
      value: json['value'],
    );
  }

  final String field;
  final String op;
  final Object? value;

  @override
  List<Object?> get props => [field, op, value];
}

final class ConditionGroup extends Equatable {
  const ConditionGroup({
    this.all = const [],
    this.any = const [],
  });

  factory ConditionGroup.fromJson(Map<String, dynamic> json) {
    final rawAll = json['all'] as List?;
    final rawAny = json['any'] as List?;
    return ConditionGroup(
      all: rawAll
              ?.whereType<Map<Object?, Object?>>()
              .map((m) => ConditionRule.fromJson(Map<String, dynamic>.from(m)))
              .toList(growable: false) ??
          const [],
      any: rawAny
              ?.whereType<Map<Object?, Object?>>()
              .map((m) => ConditionRule.fromJson(Map<String, dynamic>.from(m)))
              .toList(growable: false) ??
          const [],
    );
  }

  final List<ConditionRule> all;
  final List<ConditionRule> any;

  @override
  List<Object?> get props => [all, any];
}

final class FormOption extends Equatable {
  const FormOption({
    required this.value,
    required this.label,
  });

  factory FormOption.fromJson(Map<String, dynamic> json) {
    return FormOption(
      value: json['value']?.toString() ?? '',
      label: LocalizedText.fromJson(json['label']),
    );
  }

  final String value;
  final LocalizedText label;

  @override
  List<Object?> get props => [value, label];
}

final class FieldValidation extends Equatable {
  const FieldValidation({
    this.minLength,
    this.maxLength,
    this.min,
    this.max,
    this.pattern,
    this.notAfter,
    this.notBefore,
    this.mustBeTrue = false,
  });

  factory FieldValidation.fromJson(Map<String, dynamic> json) {
    return FieldValidation(
      minLength: _toInt(json['minLength']),
      maxLength: _toInt(json['maxLength']),
      min: _toInt(json['min']),
      max: _toInt(json['max']),
      pattern: json['pattern'] as String?,
      notAfter: json['notAfter'] as String?,
      notBefore: json['notBefore'] as String?,
      mustBeTrue: json['mustBeTrue'] == true,
    );
  }

  final int? minLength;
  final int? maxLength;
  final int? min;
  final int? max;
  final String? pattern;
  final String? notAfter;
  final String? notBefore;
  final bool mustBeTrue;

  @override
  List<Object?> get props => [
        minLength,
        maxLength,
        min,
        max,
        pattern,
        notAfter,
        notBefore,
        mustBeTrue,
      ];
}

final class EvidenceQuality extends Equatable {
  const EvidenceQuality({
    this.minWidth,
    this.checkBlur = false,
    this.checkBrightness = false,
  });

  factory EvidenceQuality.fromJson(Map<String, dynamic> json) {
    return EvidenceQuality(
      minWidth: _toInt(json['minWidth']),
      checkBlur: json['checkBlur'] == true,
      checkBrightness: json['checkBrightness'] == true,
    );
  }

  final int? minWidth;
  final bool checkBlur;
  final bool checkBrightness;

  @override
  List<Object?> get props => [minWidth, checkBlur, checkBrightness];
}

final class FormItem extends Equatable {
  const FormItem({
    required this.key,
    required this.type,
    required this.rawType,
    required this.label,
    required this.text,
    required this.hint,
    required this.required,
    this.visibleIf,
    this.defaultFrom,
    this.defaultValue,
    this.semantic,
    this.validation = const FieldValidation(),
    this.options = const [],
    this.optionsFrom,
    this.readOnly = false,
    this.min,
    this.max,
    this.source,
    this.overlay,
    this.evidenceType,
    this.quality,
    this.showInEvidenceStep = false,
    this.showCount = false,
    this.staffVisible = true,
    this.systemText,
    this.items = const [],
  });

  factory FormItem.fromJson(Map<String, dynamic> json) {
    final rawType = json['type']?.toString() ?? 'text';
    final parsedType = FormItemType.tryParse(rawType) ?? FormItemType.text;
    final rawVisibleIf = json['visibleIf'];
    final rawValidation = json['validation'];
    final rawOptions = json['options'] as List?;
    final rawQuality = json['quality'];
    final rawItems = json['items'] as List?;

    return FormItem(
      key: json['key']?.toString() ?? '',
      type: parsedType,
      rawType: rawType,
      label: LocalizedText.fromJson(json['label']),
      text: LocalizedText.fromJson(json['text']),
      hint: LocalizedText.fromJson(json['hint']),
      required: json['required'] == true,
      visibleIf: rawVisibleIf is Map
          ? ConditionGroup.fromJson(Map<String, dynamic>.from(rawVisibleIf))
          : null,
      defaultFrom: json['defaultFrom'] as String?,
      defaultValue: json['defaultValue'],
      semantic: json['semantic'] as String?,
      validation: rawValidation is Map
          ? FieldValidation.fromJson(Map<String, dynamic>.from(rawValidation))
          : const FieldValidation(),
      options: rawOptions
              ?.whereType<Map<Object?, Object?>>()
              .map((m) => FormOption.fromJson(Map<String, dynamic>.from(m)))
              .toList(growable: false) ??
          const [],
      optionsFrom: json['optionsFrom'] as String?,
      readOnly: json['readOnly'] == true,
      min: _toInt(json['min']),
      max: _toInt(json['max']),
      source: json['source'] as String?,
      overlay: json['overlay'] as String?,
      evidenceType: json['evidenceType'] as String?,
      quality: rawQuality is Map
          ? EvidenceQuality.fromJson(Map<String, dynamic>.from(rawQuality))
          : null,
      showInEvidenceStep: json['showInEvidenceStep'] == true,
      showCount: json['showCount'] == true,
      staffVisible: json['staffVisible'] != false,
      systemText: json['systemText'] as String?,
      items: rawItems
              ?.whereType<Map<Object?, Object?>>()
              .map((m) => FormItem.fromJson(Map<String, dynamic>.from(m)))
              .toList(growable: false) ??
          const [],
    );
  }

  final String key;
  final FormItemType type;
  final String rawType;
  final LocalizedText label;
  final LocalizedText text;
  final LocalizedText hint;
  final bool required;
  final ConditionGroup? visibleIf;
  final String? defaultFrom;
  final Object? defaultValue;
  final String? semantic;
  final FieldValidation validation;
  final List<FormOption> options;
  final String? optionsFrom;
  final bool readOnly;
  final int? min;
  final int? max;
  final String? source;
  final String? overlay;
  final String? evidenceType;
  final EvidenceQuality? quality;
  final bool showInEvidenceStep;
  final bool showCount;
  final bool staffVisible;
  final String? systemText;
  final List<FormItem> items;

  @override
  List<Object?> get props => [
        key,
        type,
        rawType,
        label,
        text,
        hint,
        required,
        visibleIf,
        defaultFrom,
        defaultValue,
        semantic,
        validation,
        options,
        optionsFrom,
        readOnly,
        min,
        max,
        source,
        overlay,
        evidenceType,
        quality,
        showInEvidenceStep,
        showCount,
        staffVisible,
        systemText,
        items,
      ];
}

final class FormSection extends Equatable {
  const FormSection({
    required this.key,
    required this.step,
    required this.title,
    required this.items,
  });

  factory FormSection.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List?;
    return FormSection(
      key: json['key']?.toString() ?? '',
      step: _toInt(json['step']) ?? 0,
      title: LocalizedText.fromJson(json['title']),
      items: rawItems
              ?.whereType<Map<Object?, Object?>>()
              .map((m) => FormItem.fromJson(Map<String, dynamic>.from(m)))
              .toList(growable: false) ??
          const [],
    );
  }

  final String key;
  final int step;
  final LocalizedText title;
  final List<FormItem> items;

  @override
  List<Object?> get props => [key, step, title, items];
}

final class ClaimFormSchema extends Equatable {
  const ClaimFormSchema({
    required this.schemaId,
    required this.version,
    required this.status,
    required this.sections,
    this.acceptedUntil,
    this.rawJson = const {},
  });

  factory ClaimFormSchema.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'] as List?;
    final rawAcceptedUntil = json['acceptedUntil'] as String?;
    return ClaimFormSchema(
      schemaId: json['schemaId']?.toString() ?? 'claim_default',
      version: _toInt(json['version']) ?? 1,
      status: json['status']?.toString() ?? 'published',
      acceptedUntil: rawAcceptedUntil != null
          ? DateTime.tryParse(rawAcceptedUntil)
          : null,
      sections: rawSections
              ?.whereType<Map<Object?, Object?>>()
              .map((m) => FormSection.fromJson(Map<String, dynamic>.from(m)))
              .toList(growable: false) ??
          const [],
      rawJson: Map<String, dynamic>.unmodifiable(json),
    );
  }

  final String schemaId;
  final int version;
  final String status;
  final DateTime? acceptedUntil;
  final List<FormSection> sections;
  final Map<String, dynamic> rawJson;

  FormSection? sectionForStep(int step) {
    for (final s in sections) {
      if (s.step == step) return s;
    }
    return null;
  }

  String? fieldKeyBySemantic(String semanticTag) {
    for (final section in sections) {
      for (final item in section.items) {
        if (item.semantic == semanticTag) return item.key;
      }
    }
    return null;
  }

  Iterable<FormItem> allEvidenceSlots() sync* {
    for (final section in sections) {
      for (final item in section.items) {
        if (item.type.isSlot) yield item;
      }
    }
  }

  List<FormItem> evidenceStepSlots() {
    final ordered = <FormItem>[];
    final seen = <String>{};

    void addIfNew(FormItem item) {
      if (seen.add(item.key)) ordered.add(item);
    }

    for (final section in sections) {
      if (section.step == 1) {
        for (final item in section.items) {
          if (item.type.isSlot && item.showInEvidenceStep) addIfNew(item);
        }
      }
    }
    final step9 = sectionForStep(9);
    if (step9 != null) {
      for (final item in step9.items) {
        if (item.type.isSlot) addIfNew(item);
      }
    }
    for (final section in sections) {
      if (section.step != 9) {
        for (final item in section.items) {
          if (item.type.isSlot && item.showInEvidenceStep) addIfNew(item);
        }
      }
    }
    return List<FormItem>.unmodifiable(ordered);
  }

  @override
  List<Object?> get props => [
        schemaId,
        version,
        status,
        acceptedUntil,
        sections,
      ];
}

int? _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
