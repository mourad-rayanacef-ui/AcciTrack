import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/lint_form_schema.dart' as linter;

void main() {
  test('lint_form_schema passes on assets/forms/claim_form.v1.json', () {
    final raw = jsonDecode(
      File('assets/forms/claim_form.v1.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    final errors = linter.lintClaimFormSchema(raw);
    expect(errors, isEmpty);
  });

  test(
    'lint_form_schema rejects duplicate keys, bad types, and gallery source',
    () {
    final malformed = <String, dynamic>{
      'schemaId': 'bad',
      'version': 1,
      'status': 'published',
      'sections': [
        {
          'key': 's1',
          'step': 1,
          'title': {'en': 'Step 1'},
          'items': [
            {'key': 'dup', 'type': 'text'},
            {'key': 'dup', 'type': 'unknownWidget'},
            {
              'key': 'slot1',
              'type': 'photoSlot',
              'source': 'gallery',
              'min': 3,
              'max': 1,
            },
          ],
        },
      ],
    };

    final errors = linter.lintClaimFormSchema(malformed);
    expect(errors.length, greaterThanOrEqualTo(3));
  });
}
