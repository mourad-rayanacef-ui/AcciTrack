import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/form_engine/form_validator.dart';

void main() {
  final fixturesDir = Directory('../../shared/form_engine/fixtures');

  test('shared fixtures directory contains at least 60 JSON fixtures', () {
    expect(fixturesDir.existsSync(), isTrue);
    final files = fixturesDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    expect(files.length, greaterThanOrEqualTo(60));
  });

  group('FormValidator parity against shared/form_engine/fixtures', () {
    final files = fixturesDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    for (final file in files) {
      final raw = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final name = raw['name']?.toString() ?? file.uri.pathSegments.last;

      test(name, () {
        final schema = ClaimFormSchema.fromJson(
          Map<String, dynamic>.from(raw['schema'] as Map),
        );
        final now = DateTime.parse(raw['now'] as String).toUtc();
        final wilayaCodes = (raw['wilayaCodes'] as List?)
            ?.map((e) => e.toString())
            .toSet();

        final answers = Map<String, dynamic>.from(
          (raw['answers'] as Map?) ?? const <String, dynamic>{},
        );
        final rawGroups = (raw['groups'] as Map?) ?? const <String, dynamic>{};
        final groups = <String, List<Map<String, dynamic>>>{
          for (final entry in rawGroups.entries)
            entry.key.toString(): (entry.value as List)
                .whereType<Map<Object?, Object?>>()
                .map(Map<String, dynamic>.from)
                .toList(),
        };
        final rawSlots =
            (raw['evidenceSlots'] as Map?) ?? const <String, dynamic>{};
        final evidenceSlots = <String, List<String>>{
          for (final entry in rawSlots.entries)
            entry.key.toString():
                (entry.value as List).map((e) => e.toString()).toList(),
        };

        final expectedErrors = Map<String, String>.from(
          ((raw['expectedErrors'] as Map?) ?? const <String, dynamic>{}).map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          ),
        );

        final result = FormValidator.validate(
          schema: schema,
          answers: answers,
          groups: groups,
          evidenceSlots: evidenceSlots,
          validWilayaCodes: wilayaCodes,
          now: now,
        );

        expect(result.errors, equals(expectedErrors));

        if (raw.containsKey('expectedPrunedAnswers')) {
          expect(result.pruned.answers, equals(raw['expectedPrunedAnswers']));
        }
        if (raw.containsKey('expectedPrunedGroups')) {
          expect(result.pruned.groups, equals(raw['expectedPrunedGroups']));
        }
        if (raw.containsKey('expectedPrunedSlots')) {
          expect(
            result.pruned.evidenceSlots,
            equals(raw['expectedPrunedSlots']),
          );
        }
      });
    }
  });
}
