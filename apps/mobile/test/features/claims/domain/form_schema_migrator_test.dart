import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema_migrator.dart';

void main() {
  final now = DateTime(2026, 6, 15, 12);

  test(
    'isPinnedVersionAccepted honours acceptedUntil and deprecated status',
    () {
      final activePinned = ClaimFormSchema.fromJson(const {
        'schemaId': 'claim_default',
        'version': 1,
        'status': 'deprecated',
        'acceptedUntil': '2026-07-01T00:00:00Z',
        'sections': <Map<String, dynamic>>[],
      });
      expect(
        FormSchemaMigrator.isPinnedVersionAccepted(activePinned, now: now),
        isTrue,
      );

      final expiredPinned = ClaimFormSchema.fromJson(const {
        'schemaId': 'claim_default',
        'version': 1,
        'status': 'deprecated',
        'acceptedUntil': '2026-06-01T00:00:00Z',
        'sections': <Map<String, dynamic>>[],
      });
      expect(
        FormSchemaMigrator.isPinnedVersionAccepted(expiredPinned, now: now),
        isFalse,
      );
    },
  );

  test(
    'migrate keeps same key+type, drops removed, warns on type change, '
    'and highlights new required fields',
    () {
      final v1 = ClaimFormSchema.fromJson(const {
        'schemaId': 'claim_default',
        'version': 1,
        'status': 'deprecated',
        'sections': [
          {
            'key': 's1',
            'step': 1,
            'title': {'en': 'Step 1'},
            'items': [
              {'key': 'keep_me', 'type': 'text', 'required': true},
              {'key': 'drop_me', 'type': 'text'},
              {'key': 'change_type', 'type': 'text'},
            ],
          },
        ],
      });

      final v2 = ClaimFormSchema.fromJson(const {
        'schemaId': 'claim_default',
        'version': 2,
        'status': 'published',
        'sections': [
          {
            'key': 's1',
            'step': 1,
            'title': {'en': 'Step 1'},
            'items': [
              {'key': 'keep_me', 'type': 'text', 'required': true},
              {'key': 'change_type', 'type': 'integer'},
              {'key': 'new_req', 'type': 'text', 'required': true},
            ],
          },
        ],
      });

      final draft = ClaimDraft.create(
        id: 'd1',
        driverUid: 'u1',
        now: now,
        answers: const {
          'keep_me': 'Preserved answer',
          'drop_me': 'Old removed answer',
          'change_type': 'Was text',
        },
      );

      final result = FormSchemaMigrator.migrate(
        fromSchema: v1,
        toSchema: v2,
        draft: draft,
        now: now,
      );

      expect(result.draft.schemaVersion, equals(2));
      expect(result.draft.answers['keep_me'], equals('Preserved answer'));
      expect(result.draft.answers.containsKey('drop_me'), isFalse);
      expect(result.draft.answers.containsKey('change_type'), isFalse);
      expect(result.warnings.length, equals(1));
      expect(result.warnings.first.key, equals('change_type'));
      expect(result.warnings.first.reason, equals('type_changed'));
      expect(result.newRequiredKeys, contains('new_req'));
    },
  );
}
