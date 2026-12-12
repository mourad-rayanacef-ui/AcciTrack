import 'package:mobile/core/utils/placeholder_image.dart';
import 'package:mobile/features/camera/domain/services/camera_source.dart';

class FakeCameraSource implements CameraSource {
  FakeCameraSource({
    this.permissionState = CameraPermissionState.granted,
    this.simulatedGps = const GpsFix(lat: 36.7538, lng: 3.0588, accuracyM: 6),
  });

  CameraPermissionState permissionState;
  final GpsFix? simulatedGps;
  bool _initialized = false;
  bool flashEnabled = false;

  @override
  bool get isInitialized => _initialized;

  @override
  Object? get previewHandle => null;

  @override
  Future<CameraPermissionState> checkPermission() async => permissionState;

  @override
  Future<CameraPermissionState> requestPermission() async {
    return permissionState = CameraPermissionState.granted;
  }

  @override
  Future<bool> openSettings() async => true;

  @override
  Future<void> initialize() async {
    _initialized = true;
  }

  @override
  Future<void> pause() async {
    _initialized = false;
  }

  @override
  Future<void> resume() async {
    _initialized = true;
  }

  @override
  Future<void> setFlash({required bool enabled}) async {
    flashEnabled = enabled;
  }

  @override
  Future<CapturedRawPhoto> capturePhoto() async {
    final bytes = PlaceholderImageGenerator.createSolidPng(
      width: 160,
      height: 120,
      red: 30,
      green: 41,
      blue: 59,
    );
    return CapturedRawPhoto(
      bytes: bytes,
      width: 1600,
      height: 1200,
    );
  }

  @override
  Future<GpsFix?> getCurrentGps({
    Duration timeout = const Duration(seconds: 4),
  }) async =>
      simulatedGps;

  @override
  Future<void> dispose() async {
    _initialized = false;
  }
}
