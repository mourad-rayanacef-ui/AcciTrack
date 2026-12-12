import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/validators/claim_form_validator.dart';

void main() {
  final schema = jsonDecode(
    File('assets/forms/claim_form.v1.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  final fixedNow = DateTime(2026, 6, 15, 14, 30);

  ClaimDraft buildValidDraft() {
    return ClaimDraft(
      id: 'draft_valid',
      driverUid: 'usr_driver_01',
      createdAt: fixedNow,
      updatedAt: fixedNow,
      answers: const {
        'vehicle': 'veh_01',
        'party_side': 'A',
        'accident_at': '2026-06-15 13:00',
        'accident_location': {
          'lat': 36.7538,
          'lng': 3.0588,
          'address': 'Alger Centre',
        },
        'other_damage': false,
        'insured_name': 'Karim Benali',
        'insured_address': '12 Rue Didouche Mourad, Alger',
        'insured_phone': '0550123456',
        'insurer_name': 'SAA',
        'policy_number': 'POL-2026-001',
        'certificate_valid_from': '2026-01-01',
        'certificate_valid_to': '2026-12-31',
        'driver_is_insured': true,
        'licence_number': 'LIC-16-998877',
        'licence_issued_on': '2020-05-10',
        'licence_issued_wilaya': '16',
        'licence_category': 'B',
        'driver_birth_date': '1992-03-14',
        'driver_habitual': true,
        'driver_lives_with_insured': true,
        'no_other_vehicle': false,
        'other_make_type': 'Peugeot 208',
        'other_plate': '54321 118 31',
        'other_insurer_name': 'CAAR',
        'other_driver_name': 'Samir Haddad',
        'circumstances': ['1'],
        'vehicle_kind': 'car',
        'gendarmerie_report': false,
        'police_report': false,
        'injuries': false,
        'garage_place': 'Alger Centre',
        'inspection_place': 'Agence SAA Alger',
        'inspection_at': '2026-06-16 10:00',
        'inspection_phone': '0550123456',
        'vehicle_stolen': false,
        'vehicle_pledged': false,
        'heavy_vehicle': false,
        'towing_other': false,
        'additional_notes': 'Clear visibility.',
      },
      evidenceSlots: const {
        'plate_closeup': ['ev_plate_1'],
        'scene_photos': ['ev_scene_1', 'ev_scene_2'],
        'damage_photos': ['ev_dmg_1', 'ev_dmg_2'],
        'constat_front': ['ev_front_1'],
        'constat_back': ['ev_back_1'],
      },
      declarationAccepted: true,
      signatureStrokes: const [
        [1.0, 2.0, 3.0, 4.0],
      ],
    );
  }

  group('ClaimFormValidator - all 11 steps (dev flavor)', () {
    test('valid complete draft passes all 11 steps', () {
      final draft = buildValidDraft();
      final failures = ClaimFormValidator.validateAllSteps(
        schema,
        draft,
        now: fixedNow,
      );
      expect(failures, isEmpty);
    });

    test('Step 1 validates vehicle and party_side', () {
      final bad = buildValidDraft().copyWith(answers: const {});
      final errors = ClaimFormValidator.validateStep(1, schema, bad);
      expect(errors.keys, containsAll(['vehicle', 'party_side']));
    });

    test(
      'Step 2 validates accident_at, location, maxLength, and other_damage',
      () {
      final answers = Map<String, dynamic>.from(buildValidDraft().answers);
      answers['accident_at'] = '2026-06-20 12:00'; // future
      answers['accident_location'] = <String, dynamic>{};
      answers['exact_place'] = 'x' * 201;
      answers['other_damage'] = true; // makes other_damage_details required

      final bad = buildValidDraft().copyWith(answers: answers);
      final errors = ClaimFormValidator.validateStep(
        2,
        schema,
        bad,
        now: fixedNow,
      );
      expect(
        errors.keys,
        containsAll([
          'accident_at',
          'accident_location',
          'exact_place',
          'other_damage_details',
        ]),
      );
    });

    test(
      'Step 3 validates phone, dates, wilaya, category, booleans, and driver',
      () {
      final answers = Map<String, dynamic>.from(buildValidDraft().answers);
      answers['insured_phone'] = '12345';
      answers['certificate_valid_from'] = '2026-02-30'; // impossible date
      answers['licence_issued_on'] = '2099-01-01'; // future date
      answers['licence_issued_wilaya'] = '99'; // invalid wilaya
      answers['driver_is_insured'] = false; // shows driver_name & address
      answers.remove('driver_habitual');
      answers.remove('driver_lives_with_insured');

      final bad = buildValidDraft().copyWith(answers: answers);
      final errors = ClaimFormValidator.validateStep(
        3,
        schema,
        bad,
        now: fixedNow,
      );
      expect(
        errors.keys,
        containsAll([
          'insured_phone',
          'certificate_valid_from',
          'licence_issued_on',
          'licence_issued_wilaya',
          'driver_name',
          'driver_address',
          'driver_habitual',
          'driver_lives_with_insured',
        ]),
      );
    });

    test(
      'Step 4 validates adverse plate when identified, skips on hit-and-run',
      () {
      final answers = Map<String, dynamic>.from(buildValidDraft().answers);
      answers['other_plate'] = 'invalid-plate';
      answers.remove('other_insurer_name');

      final bad = buildValidDraft().copyWith(answers: answers);
      final errors = ClaimFormValidator.validateStep(4, schema, bad);
      expect(errors.keys, containsAll(['other_plate', 'other_insurer_name']));

      // Hit and run skips hidden vehicle fields
      answers['no_other_vehicle'] = true;
      final hitAndRun = buildValidDraft().copyWith(answers: answers);
      expect(ClaimFormValidator.validateStep(4, schema, hitAndRun), isEmpty);
    });

    test('Step 5 allows empty or valid circumstances and ignores infoText', () {
      final answers = Map<String, dynamic>.from(buildValidDraft().answers)
        ..remove('circumstances');
      final draft = buildValidDraft().copyWith(answers: answers);
      expect(ClaimFormValidator.validateStep(5, schema, draft), isEmpty);
    });

    test('Step 6 validates vehicle_kind and maxLength 500 on textareas', () {
      final answers = Map<String, dynamic>.from(buildValidDraft().answers)
        ..remove('vehicle_kind')
        ..['apparent_damage'] = 'd' * 501
        ..['observations'] = 'o' * 501;

      final bad = buildValidDraft().copyWith(answers: answers);
      final errors = ClaimFormValidator.validateStep(6, schema, bad);
      expect(
        errors.keys,
        containsAll(['vehicle_kind', 'apparent_damage', 'observations']),
      );
    });

    test(
      'Step 7 evaluates visibleIf.any for police_station and injured group',
      () {
      final answers = Map<String, dynamic>.from(buildValidDraft().answers);
      answers['gendarmerie_report'] = true; // OR condition makes station req
      answers['injuries'] = true; // min 1 injured person required

      final badNoEntries = buildValidDraft().copyWith(answers: answers);
      final errors = ClaimFormValidator.validateStep(7, schema, badNoEntries);
      expect(errors.keys, containsAll(['police_station', 'injured']));

      // Add an incomplete injured entry + out-of-range age
      final withBadEntry = badNoEntries.copyWith(
        answers: {...answers, 'police_station': 'Brigade Bab Ezzouar'},
        groups: const {
          'injured': [
            {'name': '', 'age': 150},
          ],
        },
      );
      final entryErrors = ClaimFormValidator.validateStep(
        7,
        schema,
        withBadEntry,
      );
      expect(
        entryErrors.keys,
        containsAll([
          'injured',
          'injured.0.name',
          'injured.0.age',
          'injured.0.injury_nature',
          'injured.0.situation',
        ]),
      );
    });

    test(
      'Step 8 validates notBefore, phone, and conditional heavy weight',
      () {
      final answers = Map<String, dynamic>.from(buildValidDraft().answers);
      answers['inspection_at'] = '2026-06-15 10:00'; // > 1h before fixedNow
      answers['inspection_phone'] = '021123456'; // not mobile 05/06/07
      answers['heavy_vehicle'] = true;
      answers['total_weight_kg'] = 0; // below min 1

      final bad = buildValidDraft().copyWith(answers: answers);
      final errors = ClaimFormValidator.validateStep(
        8,
        schema,
        bad,
        now: fixedNow,
      );
      expect(
        errors.keys,
        containsAll(['inspection_at', 'inspection_phone', 'total_weight_kg']),
      );
    });

    test('Step 9 enforces all 5 required photo/document slots including plate_closeup', () {
      final bad = buildValidDraft().copyWith(
        evidenceSlots: const {
          'scene_photos': ['one_only'],
        },
      );
      final errors = ClaimFormValidator.validateStep(9, schema, bad);
      expect(
        errors.keys,
        containsAll([
          'plate_closeup',
          'scene_photos',
          'damage_photos',
          'constat_front',
          'constat_back',
        ]),
      );
    });

    test('Step 10 enforces maxLength 800 on additional_notes', () {
      final answers = Map<String, dynamic>.from(buildValidDraft().answers)
        ..['additional_notes'] = 'n' * 801;
      final bad = buildValidDraft().copyWith(answers: answers);
      final errors = ClaimFormValidator.validateStep(10, schema, bad);
      expect(errors.keys, contains('additional_notes'));
    });

    test('Step 11 enforces declaration and signature', () {
      final bad = buildValidDraft().copyWith(
        declarationAccepted: false,
        signatureStrokes: const [],
      );
      final errors = ClaimFormValidator.validateStep(11, schema, bad);
      expect(errors.keys, containsAll(['declaration', 'signature']));
    });
  });
}
