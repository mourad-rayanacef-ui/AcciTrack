import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/dedupe/in_flight_deduper.dart';

void main() {
  group('InFlightDeduper', () {
    test('coalesces concurrent requests with identical key', () async {
      final deduper = InFlightDeduper();
      var callCount = 0;

      Future<int> executeLongAction() async {
        callCount++;
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return 42;
      }

      final f1 = deduper.run('claims:mine', executeLongAction);
      final f2 = deduper.run('claims:mine', executeLongAction);

      expect(deduper.isInFlight('claims:mine'), isTrue);

      final results = await Future.wait([f1, f2]);
      expect(results[0], 42);
      expect(results[1], 42);
      expect(callCount, 1);

      expect(deduper.isInFlight('claims:mine'), isFalse);
    });

    test('different keys run independently', () async {
      final deduper = InFlightDeduper();
      var count = 0;

      final f1 = deduper.run('keyA', () async => ++count);
      final f2 = deduper.run('keyB', () async => ++count);

      await Future.wait([f1, f2]);
      expect(count, 2);
    });
  });
}
