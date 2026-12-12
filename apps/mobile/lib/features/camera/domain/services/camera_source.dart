import 'dart:typed_data';

import 'package:equatable/equatable.dart';

enum CameraPermissionState {
  granted,
  denied,
  permanentlyDenied,
}

final class GpsFix extends Equatable {
  const GpsFix({
    required this.lat,
    required this.lng,
    this.accuracyM,
  });

  final double lat;
  final double lng;
  final double? accuracyM;

  @override
  List<Object?> get props => [lat, lng, accuracyM];
}

final class CapturedRawPhoto extends Equatable {
  const CapturedRawPhoto({
    required this.bytes,
    this.tempFilePath,
    this.width,
    this.height,
  });

  final Uint8List bytes;
  final String? tempFilePath;
  final int? width;
  final int? height;

  @override
  List<Object?> get props => [bytes, tempFilePath, width, height];
}

abstract interface class CameraSource {
  bool get isInitialized;

  Object? get previewHandle;

  Future<CameraPermissionState> checkPermission();

  Future<CameraPermissionState> requestPermission();

  Future<bool> openSettings();

  Future<void> initialize();

  Future<void> pause();

  Future<void> resume();

  Future<void> setFlash({required bool enabled});

  Future<CapturedRawPhoto> capturePhoto();

  Future<GpsFix?> getCurrentGps({
    Duration timeout = const Duration(seconds: 4),
  });

  Future<void> dispose();
}
