import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/impact_picker.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/signature_pad.dart';
import 'package:mobile/features/claims/presentation/widgets/form_field_factory.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

void main() {
  Widget wrapWithApp(
    List<Map<String, dynamic>> items, {
    required Map<String, dynamic> values,
    required void Function(String key, dynamic val) onChanged,
  }) {
    return ProviderScope(
      overrides: [
        vehiclesRepositoryProvider.overrideWith(
          (ref) => FakeVehiclesRepository(ref.watch(seedDataProvider)),
        ),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in items)
                      FieldWidgetFactory.buildField(
                        context: context,
                        ref: ref,
                        item: item,
                        currentValue: values[item['key']],
                        onAnswerChanged: onChanged,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  testWidgets('renders all schema field types and deferred sketch', (
    tester,
  ) async {
    final recorded = <String, dynamic>{};

    final items = <Map<String, dynamic>>[
      {'key': 'info', 'type': 'infoText', 'text': {'en': 'Static note'}},
      {'key': 't', 'type': 'text', 'label': {'en': 'Text field'}},
      {
        'key': 'ta',
        'type': 'textarea',
        'label': {'en': 'Area field'},
        'validation': {'maxLength': 200},
      },
      {'key': 'num', 'type': 'integer', 'label': {'en': 'Weight'}},
      {'key': 'd', 'type': 'date', 'label': {'en': 'Date field'}},
      {'key': 'tm', 'type': 'time', 'label': {'en': 'Time field'}},
      {'key': 'dt', 'type': 'datetime', 'label': {'en': 'DateTime field'}},
      {
        'key': 'flag',
        'type': 'boolean',
        'label': {'en': 'Boolean switch'},
        'defaultValue': false,
      },
      {
        'key': 'side',
        'type': 'singleSelect',
        'label': {'en': 'Side'},
        'options': [
          {'value': 'A', 'label': {'en': 'A'}},
          {'value': 'B', 'label': {'en': 'B'}},
        ],
      },
      {
        'key': 'circ',
        'type': 'multiSelect',
        'label': {'en': 'Circumstances'},
        'showCount': true,
        'options': [
          {'value': '1', 'label': {'en': 'Parked'}},
        ],
      },
      {'key': 'ph', 'type': 'phone', 'label': {'en': 'Phone'}},
      {'key': 'pl', 'type': 'plate', 'label': {'en': 'Plate'}},
      {'key': 'loc', 'type': 'location', 'label': {'en': 'Location'}},
      {'key': 'veh', 'type': 'vehicleRef', 'label': {'en': 'Vehicle'}},
      {
        'key': 'wit',
        'type': 'group',
        'label': {'en': 'Witnesses'},
        'max': 3,
        'items': [
          {'key': 'name', 'type': 'text', 'label': {'en': 'Name'}},
        ],
      },
      {'key': 'imp', 'type': 'impactPoint', 'label': {'en': 'Impact'}},
      {'key': 'sk', 'type': 'sketch', 'label': {'en': 'Sketch'}},
      {'key': 'sig', 'type': 'signature', 'label': {'en': 'Signature'}},
    ];

    await tester.pumpWidget(
      wrapWithApp(
        items,
        values: {'ph': '0550123456', 'pl': '12345 116 16'},
        onChanged: (k, v) => recorded[k] = v,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Static note'), findsOneWidget);
    expect(find.text('Text field'), findsOneWidget);
    expect(find.text('Area field'), findsOneWidget);
    expect(find.text('0 / 200'), findsOneWidget);
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('Date field'), findsOneWidget);
    expect(find.text('Time field'), findsOneWidget);
    expect(find.text('DateTime field'), findsOneWidget);
    expect(find.text('Boolean switch'), findsOneWidget);
    expect(find.text('0 / 1'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);

    // Scroll down to verify deferred SketchPad, ImpactPicker, SignaturePad
    await tester.scrollUntilVisible(
      find.text('Signature'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ImpactPicker), findsOneWidget);
    expect(find.text('Crossroad'), findsOneWidget);
    expect(find.byType(SignaturePad), findsOneWidget);
  });

  testWidgets('phone and plate normalize input on change/blur', (tester) async {
    final recorded = <String, dynamic>{};

    await tester.pumpWidget(
      wrapWithApp(
        const [
          {'key': 'ph', 'type': 'phone', 'label': {'en': 'Phone'}},
          {'key': 'pl', 'type': 'plate', 'label': {'en': 'Plate'}},
        ],
        values: {},
        onChanged: (k, v) => recorded[k] = v,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '0550123456');
    await tester.enterText(find.byType(TextField).at(1), '12345 116 16');
    await tester.pump();

    expect(recorded['ph'], equals('+213550123456'));
    expect(recorded['pl'], equals('12345-116-16'));
  });
}
