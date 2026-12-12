import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/impact_picker.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/signature_pad.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/sketch_pad.dart';

void main() {
  group('Custom Fields Widget Tests', () {
    testWidgets('ImpactPicker renders zones and responds to taps',
        (tester) async {
      Map<String, String>? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImpactPicker(
              initialZone: 'front',
              onChanged: (pts) => selected = pts,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Point of first impact'), findsOneWidget);
      expect(find.text('Tap your vehicle'), findsOneWidget);
      expect(find.text('Moto'), findsOneWidget);
      expect(find.text('Car'), findsOneWidget);
      expect(find.text('Truck'), findsOneWidget);

      // Tap Moto button
      await tester.tap(find.text('Moto'));
      await tester.pumpAndSettle();
      expect(selected?['kind'], equals('moto'));
    });

    testWidgets('SketchPad renders road canvas, toolbar tokens and clear',
        (tester) async {
      Map<String, dynamic>? sketchData;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SketchPad(
              initialData: const <String, dynamic>{},
              onChanged: (data) => sketchData = data,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Crossroad'), findsOneWidget);
      expect(find.text('T-Junction'), findsOneWidget);
      expect(find.text('Clear'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      // Tap T-Junction template chip
      await tester.tap(find.text('T-Junction'));
      await tester.pumpAndSettle();
      expect(sketchData?['template'], equals('t_junction'));

      // Tap Clear
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(sketchData, isNotNull);
    });

    testWidgets('SignaturePad captures gesture strokes and clears',
        (tester) async {
      Map<String, dynamic>? capturedSignature;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SignaturePad(
              onChanged: (payload) => capturedSignature = payload,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Clear'), findsOneWidget);

      // Draw stroke
      final gesture = await tester.startGesture(const Offset(100, 100));
      await gesture.moveBy(const Offset(50, 50));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(capturedSignature, isNotNull);
      expect(capturedSignature!['strokes'] as List, isNotEmpty);

      // Clear
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(capturedSignature, isNull);
    });
  });
}
