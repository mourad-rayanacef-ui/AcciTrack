import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';

void main() {
  group('ClaimDraft Prototype clone', () {
    test('deeply clones answers, evidenceSlots and signatureStrokes', () {
      final now = DateTime(2026, 3, 20);
      final original = ClaimDraft(
        id: 'draft_01',
        driverUid: 'usr_01',
        createdAt: now,
        updatedAt: now,
        answers: const {
          'vehicle': 'veh_01',
          'party_side': 'A',
          'no_other_vehicle': false,
        },
        groups: const {
          'witnesses': [
            {'name': 'Ali', 'phone': '0550112233'},
          ],
        },
        evidenceSlots: const {
          'plate_closeup': ['evi_01'],
          'scene_photos': ['evi_02', 'evi_03'],
        },
        signatureStrokes: const [
          [10.0, 20.0],
          [15.0, 25.0],
        ],
      );

      final clone = original.clone();

      // Verify values are equal initially
      expect(clone.id, equals(original.id));
      expect(clone.answers, equals(original.answers));
      expect(clone.evidenceSlots, equals(original.evidenceSlots));
      expect(clone.signatureStrokes, equals(original.signatureStrokes));

      // Mutate clone's collections
      clone.answers['party_side'] = 'B';
      clone.answers['no_other_vehicle'] = true;
      clone.evidenceSlots['plate_closeup']!.add('evi_99');
      clone.groups['witnesses']!.first['name'] = 'Brahim';
      clone.signatureStrokes.add([99.0, 99.0]);

      // Assert original remains completely unaffected
      expect(original.answers['party_side'], equals('A'));
      expect(original.answers['no_other_vehicle'], isFalse);
      expect(original.evidenceSlots['plate_closeup'], equals(['evi_01']));
      expect(
        original.groups['witnesses']!.first['name'],
        equals('Ali'),
      );
      expect(original.signatureStrokes.length, equals(2));

      // Assert clone contains mutations
      expect(clone.answers['party_side'], equals('B'));
      expect(clone.answers['no_other_vehicle'], isTrue);
      expect(
        clone.evidenceSlots['plate_closeup'],
        equals(['evi_01', 'evi_99']),
      );
      expect(clone.groups['witnesses']!.first['name'], equals('Brahim'));
      expect(clone.signatureStrokes.length, equals(3));
    });
  });
}
