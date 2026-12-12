import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/features/camera/application/camera_providers.dart';
import 'package:mobile/features/camera/data/sources/fake_camera_source.dart';
import 'package:mobile/features/camera/domain/services/camera_source.dart';
import 'package:mobile/features/storage/data/repositories/fake_storage_repository.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

void main() {
  late FakeStorageRepository fakeStorageRepo;
  late CameraController controller;

  setUp(() {
    fakeStorageRepo = FakeStorageRepository(SeedData());
    controller = CameraController(
      storageRepository: fakeStorageRepo,
    );
  });

  group('CameraController & CameraState', () {
    test('initializes with default plate mode and granted permission', () {
      expect(controller.state.mode, EvidenceType.plate);
      expect(controller.state.flashEnabled, isFalse);
      expect(controller.state.permissionGranted, isTrue);
      expect(controller.state.isCapturing, isFalse);
      expect(controller.state.sessionItems, isEmpty);
      expect(controller.state.latestItem, isNull);
    });

    test('switches camera mode correctly', () {
      controller.setMode(EvidenceType.scene);
      expect(controller.state.mode, EvidenceType.scene);

      controller.setMode(EvidenceType.document);
      expect(controller.state.mode, EvidenceType.document);
    });

    test('toggles flash enabled/disabled', () {
      expect(controller.state.flashEnabled, isFalse);
      controller.toggleFlash();
      expect(controller.state.flashEnabled, isTrue);
      controller.toggleFlash();
      expect(controller.state.flashEnabled, isFalse);
    });

    test('updates permission granted state', () {
      controller.setPermission(granted: false);
      expect(controller.state.permissionGranted, isFalse);
      controller.setPermission(granted: true);
      expect(controller.state.permissionGranted, isTrue);
    });

    test('captures photo, generates placeholder, and persists in storage repo',
        () async {
      final initialItemsResult = await fakeStorageRepo.getEvidenceItems();
      final initialCount = initialItemsResult.valueOrNull?.length ?? 0;

      final item = await controller.capturePhoto();

      expect(item.id, startsWith('evi_'));
      expect(item.type, EvidenceType.plate);
      expect(item.imageBytes, isNotNull);
      expect(item.lat, 36.7538);
      expect(item.lng, 3.0588);

      expect(controller.state.sessionItems.length, 1);
      expect(controller.state.latestItem, equals(item));

      final updatedResult = await fakeStorageRepo.getEvidenceItems();
      final updatedItems = updatedResult.valueOrNull ?? [];
      expect(updatedItems.length, initialCount + 1);
      expect(updatedItems.any((i) => i.id == item.id), isTrue);
    });

    test('removes item from session list', () async {
      final item1 = await controller.capturePhoto();
      expect(controller.state.sessionItems.length, 1);

      await controller.removeSessionItem(item1.id);
      expect(controller.state.sessionItems, isEmpty);
      expect(controller.state.latestItem, isNull);
    });

    test('checks and requests permissions via CameraSource', () async {
      final fakeSource = FakeCameraSource(
        permissionState: CameraPermissionState.denied,
      );
      final ctrl = CameraController(
        storageRepository: fakeStorageRepo,
        cameraSource: fakeSource,
      );

      await ctrl.initializeIfNeeded();
      expect(ctrl.state.permissionGranted, isFalse);
      expect(ctrl.state.permissionPermanentlyDenied, isFalse);

      await ctrl.requestPermissionsAndInit();
      expect(ctrl.state.permissionGranted, isTrue);
      expect(ctrl.state.isCameraReady, isTrue);

      await ctrl.onAppPaused();
      expect(ctrl.state.isCameraReady, isFalse);

      await ctrl.onAppResumed();
      expect(ctrl.state.isCameraReady, isTrue);
    });

    test('marks permanentlyDenied when CameraSource reports permanent denial',
        () async {
      final fakeSource = FakeCameraSource(
        permissionState: CameraPermissionState.permanentlyDenied,
      );
      final ctrl = CameraController(
        storageRepository: fakeStorageRepo,
        cameraSource: fakeSource,
      );

      await ctrl.initializeIfNeeded();
      expect(ctrl.state.permissionGranted, isFalse);
      expect(ctrl.state.permissionPermanentlyDenied, isTrue);
      expect(await ctrl.openSystemSettings(), isTrue);
    });
  });
}
