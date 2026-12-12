import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/presentation/widgets/form_field_factory.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

void main() {
  group('Claim form wilaya dropdown & flavor validation behavior', () {
    testWidgets(
      'optionsFrom wilayas renders menu from wilayas.json and updates answer',
      (tester) async {
        String? selectedValue;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) {
                    return FormFieldFactory.buildField(
                      context: context,
                      ref: ref,
                      item: const {
                        'key': 'licence_issued_wilaya',
                        'type': 'singleSelect',
                        'optionsFrom': 'wilayas',
                        'label': {'en': 'Issued in wilaya'},
                        'required': true,
                      },
                      currentValue: selectedValue,
                      onAnswerChanged: (key, val) {
                        if (key == 'licence_issued_wilaya') {
                          selectedValue = val?.toString();
                        }
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        final dropdownFinder = find.byKey(
          const ValueKey('wilaya_dropdown_licence_issued_wilaya'),
        );
        expect(dropdownFinder, findsOneWidget);

        await tester.tap(dropdownFinder);
        await tester.pumpAndSettle();

        expect(find.text('01 - Adrar'), findsWidgets);
        await tester.scrollUntilVisible(
          find.text('16 - Alger'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text('16 - Alger').last);
        await tester.pumpAndSettle();

        expect(selectedValue, '16');
      },
    );

    testWidgets(
      'proto flavor ignores required validation across all 11 steps and submit',
      (tester) async {
        late WidgetRef capturedRef;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appEnvProvider.overrideWithValue(const AppEnv('proto')),
            ],
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  capturedRef = ref;
                  ref.watch(claimFormControllerProvider(null));
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        final notifier = capturedRef.read(
          claimFormControllerProvider(null).notifier,
        );

        expect(
          capturedRef.read(claimFormControllerProvider(null)).schema,
          isNotNull,
        );

        for (var step = 1; step < 11; step++) {
          notifier.nextStep();
          final currentState =
              capturedRef.read(claimFormControllerProvider(null));
          expect(
            currentState.currentStep,
            step + 1,
            reason: 'proto should advance from step $step',
          );
          expect(currentState.validationErrors, isEmpty);
        }

        expect(
          capturedRef.read(claimFormControllerProvider(null)).currentStep,
          11,
        );

        await notifier.submitClaim();
        await tester.pumpAndSettle();
        expect(
          capturedRef.read(claimFormControllerProvider(null)).submissionSuccess,
          isTrue,
        );
      },
    );

    testWidgets(
      'dev flavor enforces step 3 required fields and blocks incomplete submit',
      (tester) async {
        late WidgetRef capturedRef;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appEnvProvider.overrideWithValue(const AppEnv('dev')),
              vehiclesRepositoryProvider.overrideWith(
                (ref) => FakeVehiclesRepository(ref.watch(seedDataProvider)),
              ),
            ],
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  capturedRef = ref;
                  ref.watch(claimFormControllerProvider(null));
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        final notifier = capturedRef.read(
          claimFormControllerProvider(null).notifier,
        );

        notifier.goToStep(3);
        expect(notifier.validateCurrentStep(), isFalse);
        expect(
          capturedRef.read(claimFormControllerProvider(null)).validationErrors,
          contains('licence_issued_wilaya'),
        );

        // Even if jumping to Step 11 with signature & declaration filled,
        // submitClaim validates all 11 steps and jumps to first failing step.
        notifier.goToStep(11);
        notifier.setDeclaration(accepted: true);
        notifier.setSignature([
          [10.0, 20.0, 30.0],
        ]);
        await notifier.submitClaim();
        await tester.pumpAndSettle();

        final afterSubmit = capturedRef.read(claimFormControllerProvider(null));
        expect(afterSubmit.submissionSuccess, isFalse);
        expect(afterSubmit.currentStep, lessThan(11));
        expect(afterSubmit.validationErrors, isNotEmpty);
      },
    );
  });
}
