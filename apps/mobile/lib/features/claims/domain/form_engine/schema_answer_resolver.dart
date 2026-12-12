import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/form_engine/condition_evaluator.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';

final class ResolvedAnswerSection {
  const ResolvedAnswerSection({required this.title, required this.rows});

  final String title;
  final List<ResolvedAnswerRow> rows;
}

final class ResolvedAnswerRow {
  const ResolvedAnswerRow({required this.label, required this.value});

  final String label;
  final String value;
}

abstract final class SchemaAnswerResolver {
  static List<ResolvedAnswerSection> resolve({
    required ClaimAnswersBundle bundle,
    required ClaimFormSchema? schema,
    required String localeCode,
    bool staffOnly = false,
  }) {
    if (schema == null || schema.sections.isEmpty) {
      return [
        ResolvedAnswerSection(
          title: 'Submitted answers',
          rows: [
            for (final e in bundle.answers.entries)
              if (formatValue(e.value, null, localeCode).isNotEmpty)
                ResolvedAnswerRow(
                  label: e.key,
                  value: formatValue(e.value, null, localeCode),
                ),
            if (bundle.notes != null && bundle.notes!.trim().isNotEmpty)
              ResolvedAnswerRow(label: 'notes', value: bundle.notes!.trim()),
          ],
        ),
      ];
    }

    final scope = Map<String, dynamic>.from(bundle.answers);
    final resolved = <ResolvedAnswerSection>[];
    for (final section in schema.sections) {
      final rows = <ResolvedAnswerRow>[];
      for (final item in section.items) {
        if (!_shouldIncludeItem(item, scope, staffOnly: staffOnly)) continue;
        if (item.type == FormItemType.group) {
          final groupEntries = bundle.groups[item.key];
          if (groupEntries != null && groupEntries.isNotEmpty) {
            rows.add(
              ResolvedAnswerRow(
                label: item.label.resolve(localeCode),
                value: _formatGroupEntries(groupEntries, item, localeCode),
              ),
            );
          }
          continue;
        }
        final formatted = formatValue(
          bundle.answers[item.key],
          item,
          localeCode,
        );
        if (formatted.isNotEmpty) {
          rows.add(
            ResolvedAnswerRow(
              label: item.label.resolve(localeCode),
              value: formatted,
            ),
          );
        }
      }
      if (rows.isNotEmpty) {
        resolved.add(
          ResolvedAnswerSection(
            title: section.title.resolve(localeCode),
            rows: rows,
          ),
        );
      }
    }

    if (bundle.notes != null && bundle.notes!.trim().isNotEmpty) {
      resolved.add(
        ResolvedAnswerSection(
          title: 'Notes',
          rows: [
            ResolvedAnswerRow(label: 'Notes', value: bundle.notes!.trim()),
          ],
        ),
      );
    }
    return resolved;
  }

  static bool _shouldIncludeItem(
    FormItem item,
    Map<String, dynamic> scope, {
    required bool staffOnly,
  }) {
    if (item.type == FormItemType.infoText || item.type.isSlot) return false;
    if (staffOnly && !item.staffVisible) return false;
    if (staffOnly && item.type == FormItemType.signature) return false;
    return ConditionEvaluator.isVisible(item.visibleIf, scope);
  }

  static String _formatGroupEntries(
    List<Map<String, Object?>> entries,
    FormItem groupItem,
    String localeCode,
  ) {
    final summaries = <String>[];
    for (final entry in entries) {
      final parts = <String>[];
      for (final child in groupItem.items) {
        final v = formatValue(entry[child.key], child, localeCode);
        if (v.isNotEmpty) parts.add(v);
      }
      if (parts.isNotEmpty) {
        summaries.add(parts.join(' · '));
      }
    }
    return summaries.isEmpty ? '${entries.length}' : summaries.join('\n');
  }

  static String formatValue(Object? raw, FormItem? item, String localeCode) {
    if (raw == null) return '';
    if (raw is bool) return raw ? 'Yes' : 'No';
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return '';
      if (item != null && item.options.isNotEmpty) {
        for (final opt in item.options) {
          if (opt.value == trimmed) {
            final label = opt.label.resolve(localeCode);
            return label.isNotEmpty ? label : trimmed;
          }
        }
      }
      return trimmed;
    }
    if (raw is num) return raw.toString();
    if (raw is List) {
      if (raw.isEmpty) return '';
      return raw
          .map((e) => formatValue(e, item, localeCode))
          .where((s) => s.isNotEmpty)
          .join(', ');
    }
    if (raw is Map) {
      final address = raw['address']?.toString();
      if (address != null && address.trim().isNotEmpty) return address;
      final zone = raw['zone']?.toString();
      if (zone != null && zone.trim().isNotEmpty) return zone;
      final lat = raw['lat'];
      final lng = raw['lng'];
      if (lat != null && lng != null) return '$lat, $lng';
      if (raw['strokes'] != null || raw['strokesJson'] != null) {
        return 'Recorded';
      }
    }
    return raw.toString();
  }
}
