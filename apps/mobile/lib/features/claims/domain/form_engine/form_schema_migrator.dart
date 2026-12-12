import 'package:equatable/equatable.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';

final class SchemaMigrationWarning extends Equatable {
  const SchemaMigrationWarning({
    required this.key,
    required this.reason,
  });

  final String key;
  final String reason;

  @override
  List<Object?> get props => [key, reason];
}

final class SchemaMigrationResult extends Equatable {
  const SchemaMigrationResult({
    required this.draft,
    required this.warnings,
    required this.newRequiredKeys,
  });

  final ClaimDraft draft;
  final List<SchemaMigrationWarning> warnings;
  final Set<String> newRequiredKeys;

  bool get hasWarnings => warnings.isNotEmpty;

  @override
  List<Object?> get props => [draft, warnings, newRequiredKeys];
}

final class FormSchemaMigrator {
  const FormSchemaMigrator._();

  static bool isPinnedVersionAccepted(
    ClaimFormSchema pinnedSchema, {
    required DateTime now,
    int? latestVersion,
  }) {
    if (pinnedSchema.acceptedUntil != null) {
      return !now.isAfter(pinnedSchema.acceptedUntil!);
    }
    if (pinnedSchema.status == 'deprecated') {
      return false;
    }
    if (latestVersion != null && pinnedSchema.version > latestVersion) {
      return false;
    }
    return true;
  }

  static SchemaMigrationResult migrate({
    required ClaimFormSchema fromSchema,
    required ClaimFormSchema toSchema,
    required ClaimDraft draft,
    required DateTime now,
  }) {
    final fromItems = _indexItems(fromSchema);
    final toItems = _indexItems(toSchema);

    final nextAnswers = <String, dynamic>{};
    final nextGroups = <String, List<Map<String, dynamic>>>{};
    final nextSlots = <String, List<String>>{};
    final warnings = <SchemaMigrationWarning>[];
    final newRequiredKeys = <String>{};

    for (final entry in toItems.entries) {
      final key = entry.key;
      final toItem = entry.value;
      if (toItem.type == FormItemType.infoText) continue;

      final fromItem = fromItems[key];
      if (fromItem == null) {
        if (toItem.required) {
          newRequiredKeys.add(key);
        }
        continue;
      }

      if (fromItem.type != toItem.type) {
        warnings.add(
          SchemaMigrationWarning(key: key, reason: 'type_changed'),
        );
        if (toItem.required) {
          newRequiredKeys.add(key);
        }
        continue;
      }

      if (toItem.type.isSlot) {
        final existing = draft.evidenceSlots[key];
        if (existing != null && existing.isNotEmpty) {
          nextSlots[key] = List<String>.from(existing);
        }
        continue;
      }

      if (toItem.type == FormItemType.group) {
        final existingEntries = draft.groups[key];
        if (existingEntries != null) {
          final fromSubs = {for (final s in fromItem.items) s.key: s};
          final toSubs = {for (final s in toItem.items) s.key: s};
          final migratedEntries = <Map<String, dynamic>>[];
          for (var i = 0; i < existingEntries.length; i++) {
            final row = existingEntries[i];
            final migratedRow = <String, dynamic>{};
            for (final subEntry in toSubs.entries) {
              final subKey = subEntry.key;
              final toSub = subEntry.value;
              if (toSub.type == FormItemType.infoText) continue;
              final fromSub = fromSubs[subKey];
              if (fromSub == null) {
                if (toSub.required) {
                  newRequiredKeys.add('$key.$i.$subKey');
                }
                continue;
              }
              if (fromSub.type != toSub.type) {
                warnings.add(
                  SchemaMigrationWarning(
                    key: '$key.$subKey',
                    reason: 'type_changed',
                  ),
                );
                if (toSub.required) {
                  newRequiredKeys.add('$key.$i.$subKey');
                }
                continue;
              }
              if (row.containsKey(subKey) && row[subKey] != null) {
                migratedRow[subKey] = row[subKey];
              }
            }
            migratedEntries.add(migratedRow);
          }
          nextGroups[key] = migratedEntries;
        }
        continue;
      }

      if (draft.answers.containsKey(key) && draft.answers[key] != null) {
        nextAnswers[key] = draft.answers[key];
      }
    }

    final migratedDraft = draft.copyWith(
      schemaId: toSchema.schemaId,
      schemaVersion: toSchema.version,
      answers: nextAnswers,
      groups: nextGroups,
      evidenceSlots: nextSlots,
      updatedAt: now,
    );

    return SchemaMigrationResult(
      draft: migratedDraft,
      warnings: List.unmodifiable(warnings),
      newRequiredKeys: Set.unmodifiable(newRequiredKeys),
    );
  }

  static Map<String, FormItem> _indexItems(ClaimFormSchema schema) {
    final out = <String, FormItem>{};
    for (final section in schema.sections) {
      for (final item in section.items) {
        out[item.key] = item;
      }
    }
    return out;
  }
}
