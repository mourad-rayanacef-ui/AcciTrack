import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';

final class ConditionEvaluator {
  const ConditionEvaluator._();

  static bool isVisible(
    ConditionGroup? visibleIf,
    Map<String, dynamic> scope,
  ) {
    if (visibleIf == null) return true;
    if (visibleIf.all.isNotEmpty && !_matchesAll(visibleIf.all, scope)) {
      return false;
    }
    if (visibleIf.any.isNotEmpty && !_matchesAny(visibleIf.any, scope)) {
      return false;
    }
    return true;
  }

  static bool isRawVisible(
    Object? rawVisibleIf,
    Map<String, dynamic> scope,
  ) {
    if (rawVisibleIf is! Map) return true;
    return isVisible(
      ConditionGroup.fromJson(Map<String, dynamic>.from(rawVisibleIf)),
      scope,
    );
  }

  static bool _matchesAll(
    List<ConditionRule> rules,
    Map<String, dynamic> scope,
  ) {
    for (final rule in rules) {
      if (!evaluateRule(rule, scope)) return false;
    }
    return true;
  }

  static bool _matchesAny(
    List<ConditionRule> rules,
    Map<String, dynamic> scope,
  ) {
    for (final rule in rules) {
      if (evaluateRule(rule, scope)) return true;
    }
    return false;
  }

  static bool evaluateRule(
    ConditionRule rule,
    Map<String, dynamic> scope,
  ) {
    final actual = scope[rule.field];
    final expected = rule.value;

    switch (rule.op) {
      case 'eq':
        return _equals(actual, expected);
      case 'ne':
        return !_equals(actual, expected);
      case 'in':
        return expected is List && expected.any((e) => _equals(actual, e));
      case 'notIn':
        return expected is List && !expected.any((e) => _equals(actual, e));
      case 'isEmpty':
        return isEmptyValue(actual);
      case 'notEmpty':
        return !isEmptyValue(actual);
      case 'gt':
      case 'gte':
      case 'lt':
      case 'lte':
        final aNum = _toNum(actual);
        final eNum = _toNum(expected);
        if (aNum == null || eNum == null) return false;
        return switch (rule.op) {
          'gt' => aNum > eNum,
          'gte' => aNum >= eNum,
          'lt' => aNum < eNum,
          _ => aNum <= eNum,
        };
      default:
        return true;
    }
  }

  static bool isEmptyValue(Object? value) {
    if (value == null) return true;
    if (value is String) return value.trim().isEmpty;
    if (value is List) return value.isEmpty;
    if (value is Map) return value.isEmpty;
    return false;
  }

  static PrunedFormPayload pruneHidden({
    required ClaimFormSchema schema,
    required Map<String, dynamic> answers,
    Map<String, List<Map<String, dynamic>>> groups = const {},
    Map<String, List<String>> evidenceSlots = const {},
  }) {
    final keptAnswers = <String, dynamic>{};
    final keptGroups = <String, List<Map<String, dynamic>>>{};
    final keptSlots = <String, List<String>>{};

    for (final section in schema.sections) {
      for (final item in section.items) {
        if (!isVisible(item.visibleIf, answers)) continue;
        if (item.type == FormItemType.infoText) continue;

        if (item.type.isSlot) {
          final slotVal = evidenceSlots[item.key];
          if (slotVal != null) {
            keptSlots[item.key] = List<String>.from(slotVal);
          }
          continue;
        }

        if (item.type == FormItemType.group) {
          final entries = groups[item.key];
          if (entries != null) {
            keptGroups[item.key] = [
              for (final entry in entries)
                _pruneGroupEntry(item.items, entry),
            ];
          }
          continue;
        }

        if (answers.containsKey(item.key) && answers[item.key] != null) {
          keptAnswers[item.key] = answers[item.key];
        }
      }
    }

    return PrunedFormPayload(
      answers: keptAnswers,
      groups: keptGroups,
      evidenceSlots: keptSlots,
    );
  }

  static Map<String, dynamic> _pruneGroupEntry(
    List<FormItem> subItems,
    Map<String, dynamic> entry,
  ) {
    final out = <String, dynamic>{};
    for (final sub in subItems) {
      if (sub.type == FormItemType.infoText) continue;
      if (!isVisible(sub.visibleIf, entry)) continue;
      if (entry.containsKey(sub.key) && entry[sub.key] != null) {
        out[sub.key] = entry[sub.key];
      }
    }
    return out;
  }

  static bool _equals(Object? a, Object? b) {
    if (a is num && b is num) return a == b;
    return a == b;
  }

  static num? _toNum(Object? v) {
    if (v is num && !v.isNaN && !v.isInfinite) return v;
    if (v is String) {
      final trimmed = v.trim();
      if (trimmed.isEmpty) return null;
      return num.tryParse(trimmed);
    }
    return null;
  }
}

final class PrunedFormPayload {
  const PrunedFormPayload({
    required this.answers,
    required this.groups,
    required this.evidenceSlots,
  });

  final Map<String, dynamic> answers;
  final Map<String, List<Map<String, dynamic>>> groups;
  final Map<String, List<String>> evidenceSlots;
}
