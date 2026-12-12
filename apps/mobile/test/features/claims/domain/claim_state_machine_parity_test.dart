import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/claims/domain/state_machine/claim_state_machine.dart';

void main() {
  group('Claim state machine parity (S6.7)', () {
    test('asset copy matches shared/state_machines/claim.json verbatim', () {
      final canonical = jsonDecode(
        File('../../shared/state_machines/claim.json').readAsStringSync(),
      );
      final bundled = jsonDecode(
        File('assets/data/claim_state_machine.json').readAsStringSync(),
      );
      expect(bundled, equals(canonical));
    });

    test('matches shared claim_transitions fixtures identically', () {
      final machineJson = jsonDecode(
        File('../../shared/state_machines/claim.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final machine = ClaimStateMachine.fromJson(machineJson);

      final fixtures = jsonDecode(
        File('../../shared/state_machines/fixtures/claim_transitions.json')
            .readAsStringSync(),
      ) as List<dynamic>;

      for (final raw in fixtures) {
        final fx = raw as Map<String, dynamic>;
        final actual = machine.canTransition(
          from: fx['from'] as String,
          to: fx['to'] as String,
          actor: fx['actor'] as String,
          satisfiedGuards: (fx['guards'] as List).cast<String>().toSet(),
        );
        expect(actual, equals(fx['expected']), reason: fx['name'] as String);
      }
    });
  });
}
