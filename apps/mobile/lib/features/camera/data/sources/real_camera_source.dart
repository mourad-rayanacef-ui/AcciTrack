import 'dart:async';

import 'package:camera/camera.dart' as cam;
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mobile/features/camera/domain/services/camera_source.dart';
import 'package:permission_handler/permission_handler.dart';

class RealCameraSource implements CameraSource {
  cam.CameraController? _controller;
  bool _isDisposed = false;
  bool _flashEnabled = false;

  @override
  bool get isInitialized =>
      _controller != null && _controller!.value.isInitialized;

  @override
  Object? get previewHandle => _controller;

  @override
  Future<CameraPermissionState> checkPermission() async {
    final status = await Permission.camera.status;
    return _mapPermissionStatus(status);
  }

  @override
  Future<CameraPermissionState> requestPermission() async {
    final statuses = await [
      Permission.camera,
      Permission.locationWhenInUse,
    ].request();
    final cameraStatus =
        statuses[Permission.camera] ?? await Permission.camera.status;
    return _mapPermissionStatus(cameraStatus);
  }

  CameraPermissionState _mapPermissionStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return CameraPermissionState.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return CameraPermissionState.permanentlyDenied;
    }
    return CameraPermissionState.denied;
  }

  @override
  Future<bool> openSettings() => openAppSettings();

  @override
  Future<void> initialize() async {
    if (_isDisposed) return;
    final cameras = await cam.availableCameras();
    if (cameras.isEmpty) {
      throw StateError('No cameras available on this device');
    }

    final backCamera = cameras.firstWhere(
      (c) => c.lensDirection == cam.CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    final previous = _controller;
    _controller = null;
    if (previous != null) {
      await previous.dispose();
    }

    final controller = cam.CameraController(
      backCamera,
      cam.ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: cam.ImageFormatGroup.jpeg,
    );

    await controller.initialize();
    if (_isDisposed) {
      await controller.dispose();
      return;
    }

    try {
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
      await controller.setFlashMode(
        _flashEnabled ? cam.FlashMode.torch : cam.FlashMode.off,
      );
    } catch (_) {

    }

    _controller = controller;
  }

  @override
  Future<void> pause() async {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      await controller.dispose();
    }
  }

  @override
  Future<void> resume() async {
    if (_isDisposed) return;
    final perm = await checkPermission();
    if (perm == CameraPermissionState.granted) {
      await initialize();
    }
  }

  @override
  Future<void> setFlash({required bool enabled}) async {
    _flashEnabled = enabled;
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.setFlashMode(
        enabled ? cam.FlashMode.torch : cam.FlashMode.off,
      );
    } catch (_) {

    }
  }

  @override
  Future<CapturedRawPhoto> capturePhoto() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw StateError('Camera is not initialized');
    }
    final xfile = await controller.takePicture();
    final bytes = await xfile.readAsBytes();
    return CapturedRawPhoto(
      bytes: bytes,
      tempFilePath: xfile.path,
    );
  }

  @override
  Future<GpsFix?> getCurrentGps({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return null;
      }

      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        ).timeout(timeout);
        return GpsFix(
          lat: pos.latitude,
          lng: pos.longitude,
          accuracyM: pos.accuracy,
        );
      } on TimeoutException {
        final last = await Geolocator.getLastKnownPosition();
        if (last == null) return null;
        return GpsFix(
          lat: last.latitude,
          lng: last.longitude,
          accuracyM: last.accuracy,
        );
      }
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> dispose() async {
    _isDisposed = true;
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      await controller.dispose();
    }
  }
}
