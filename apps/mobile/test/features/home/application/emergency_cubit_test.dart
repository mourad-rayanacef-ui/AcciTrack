import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/home/application/emergency_cubit.dart';
import 'package:mobile/features/home/application/emergency_providers.dart';

void main() {
  const config = EmergencyConfig(
    police: '17',
    gendarmerie: '1055',
    civilProtection: '14',
    ambulance: '115',
  );

  group('EmergencyCubit', () {
    test('initial state has empty checklist and no dialed number', () {
      final cubit = EmergencyCubit(
        config: config,
        callLauncher: (_) {},
      );
      addTearDown(cubit.close);

      expect(cubit.state.completedCount, 0);
      expect(cubit.state.completedSteps, isEmpty);
      expect(cubit.state.lastDialedNumber, isNull);
    });

    test('toggleStep marks and unmarks steps', () async {
      final cubit = EmergencyCubit(
        config: config,
        callLauncher: (_) {},
      );
      addTearDown(cubit.close);

      cubit
        ..toggleStep(1)
        ..toggleStep(3);
      expect(cubit.state.completedSteps, {1, 3});
      expect(cubit.state.isStepDone(1), isTrue);
      expect(cubit.state.completedCount, 2);

      cubit.toggleStep(1);
      expect(cubit.state.completedSteps, {3});
      expect(cubit.state.isStepDone(1), isFalse);

      cubit.resetChecklist();
      expect(cubit.state.completedSteps, isEmpty);
    });

    test('dialNumber invokes callLauncher and records lastDialedNumber', () {
      String? dialed;
      final cubit = EmergencyCubit(
        config: config,
        callLauncher: (number) => dialed = number,
      );
      addTearDown(cubit.close);

      cubit.dialNumber('1055');

      expect(dialed, '1055');
      expect(cubit.state.lastDialedNumber, '1055');
    });
  });
}
