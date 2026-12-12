import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/database/database_key_storage.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late SecureDatabaseKeyStorage keyStorage;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    keyStorage = SecureDatabaseKeyStorage(
      secureStorage: mockStorage,
      storageKey: 'test_db_key',
    );
  });

  group('DatabaseKeyStorage', () {
    test('returns existing key when available', () async {
      when(() => mockStorage.read(key: 'test_db_key'))
          .thenAnswer((_) async => 'existing-secret-key-1234');

      final key = await keyStorage.getOrCreateKey();

      expect(key, equals('existing-secret-key-1234'));
      verify(() => mockStorage.read(key: 'test_db_key')).called(1);
      verifyNever(
        () => mockStorage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      );
    });

    test('generates and saves new 256-bit key when none exists', () async {
      when(() => mockStorage.read(key: 'test_db_key'))
          .thenAnswer((_) async => null);
      when(
        () => mockStorage.write(
          key: 'test_db_key',
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});

      final key = await keyStorage.getOrCreateKey();

      expect(key, isNotEmpty);
      expect(key.length, greaterThanOrEqualTo(32));
      verify(() => mockStorage.write(key: 'test_db_key', value: key)).called(1);
    });

    test('clearKey deletes the key from storage', () async {
      when(() => mockStorage.delete(key: 'test_db_key'))
          .thenAnswer((_) async {});

      await keyStorage.clearKey();

      verify(() => mockStorage.delete(key: 'test_db_key')).called(1);
    });
  });
}
