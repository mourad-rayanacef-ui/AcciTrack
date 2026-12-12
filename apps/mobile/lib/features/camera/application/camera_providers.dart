import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/notifications/deadline_notification_service.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/camera/data/services/fake_evidence_capture_facade.dart';
import 'package:mobile/features/camera/data/services/local_evidence_capture_facade.dart';
import 'package:mobile/features/camera/data/sources/fake_camera_source.dart';
import 'package:mobile/features/camera/data/sources/real_camera_source.dart';
import 'package:mobile/features/camera/domain/services/camera_source.dart';
import 'package:mobile/features/camera/domain/services/evidence_capture_facade.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/scene_session.dart';
import 'package:mobile/features/storage/domain/repositories/scene_session_repository.dart';
import 'package:mobile/features/storage/domain/repositories/storage_repository.dart';

class CameraState extends Equatable {
  const CameraState({
    this.mode = EvidenceType.plate,
    this.flashEnabled = false,
    this.permissionGranted = true,
    this.permissionPermanentlyDenied = false,
    this.isCameraReady = false,
    this.isCapturing = false,
    this.isSceneSession = false,
    this.activeSceneSession,
    this.gpsAccuracyM = 6.0,
    this.gpsTimeLabel = '14:32',
    this.sessionItems = const [],
    this.latestItem,
    this.expectedPlate = '12345 116 16',
    this.errorMessage,
  });

  static const int maxSceneSessionPhotos = 20;

  final EvidenceType mode;
  final bool flashEnabled;
  final bool permissionGranted;
  final bool permissionPermanentlyDenied;
  final bool isCameraReady;
  final bool isCapturing;
  final bool isSceneSession;
  final SceneSession? activeSceneSession;
  final double? gpsAccuracyM;
  final String gpsTimeLabel;
  final List<EvidenceItem> sessionItems;
  final EvidenceItem? latestItem;
  final String expectedPlate;
  final String? errorMessage;

  bool get isSceneLimitReached =>
      isSceneSession && sessionItems.length >= maxSceneSessionPhotos;

  CameraState copyWith({
    EvidenceType? mode,
    bool? flashEnabled,
    bool? permissionGranted,
    bool? permissionPermanentlyDenied,
    bool? isCameraReady,
    bool? isCapturing,
    bool? isSceneSession,
    SceneSession? activeSceneSession,
    double? gpsAccuracyM,
    bool clearGpsAccuracy = false,
    String? gpsTimeLabel,
    List<EvidenceItem>? sessionItems,
    EvidenceItem? latestItem,
    bool clearLatestItem = false,
    String? expectedPlate,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CameraState(
      mode: mode ?? this.mode,
      flashEnabled: flashEnabled ?? this.flashEnabled,
      permissionGranted: permissionGranted ?? this.permissionGranted,
      permissionPermanentlyDenied:
          permissionPermanentlyDenied ?? this.permissionPermanentlyDenied,
      isCameraReady: isCameraReady ?? this.isCameraReady,
      isCapturing: isCapturing ?? this.isCapturing,
      isSceneSession: isSceneSession ?? this.isSceneSession,
      activeSceneSession: activeSceneSession ?? this.activeSceneSession,
      gpsAccuracyM:
          clearGpsAccuracy ? null : (gpsAccuracyM ?? this.gpsAccuracyM),
      gpsTimeLabel: gpsTimeLabel ?? this.gpsTimeLabel,
      sessionItems: sessionItems ?? this.sessionItems,
      latestItem: clearLatestItem ? null : (latestItem ?? this.latestItem),
      expectedPlate: expectedPlate ?? this.expectedPlate,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        mode,
        flashEnabled,
        permissionGranted,
        permissionPermanentlyDenied,
        isCameraReady,
        isCapturing,
        isSceneSession,
        activeSceneSession,
        gpsAccuracyM,
        gpsTimeLabel,
        sessionItems,
        latestItem,
        expectedPlate,
        errorMessage,
      ];
}

class CameraController extends StateNotifier<CameraState> {
  CameraController({
    required this.storageRepository,
    CameraSource? cameraSource,
    EvidenceCaptureFacade? evidenceCaptureFacade,
    SceneSessionRepository? sceneSessionRepository,
    DeadlineNotificationService? notificationService,
    Clock clock = const SystemClock(),
    EvidenceType initialMode = EvidenceType.plate,
    bool isSceneSession = false,
    this.ownerUid = 'usr_driver_01',
    String expectedPlate = '12345 116 16',
    Future<String?> Function()? resolveDefaultVehicleId,
  })  : _cameraSource = cameraSource ?? FakeCameraSource(),
        _sceneSessionRepository = sceneSessionRepository,
        _notificationService = notificationService,
        _clock = clock,
        _resolveDefaultVehicleId = resolveDefaultVehicleId,
        super(
          CameraState(
            mode: initialMode,
            isSceneSession: isSceneSession,
            expectedPlate: expectedPlate,
          ),
        ) {
    _captureFacade = evidenceCaptureFacade ??
        FakeEvidenceCaptureFacade(
          cameraSource: _cameraSource,
          storageRepository: storageRepository,
          clock: _clock,
        );
  }

  final StorageRepository storageRepository;
  final CameraSource _cameraSource;
  late final EvidenceCaptureFacade _captureFacade;
  final SceneSessionRepository? _sceneSessionRepository;
  final DeadlineNotificationService? _notificationService;
  final Clock _clock;
  final String ownerUid;
  final Future<String?> Function()? _resolveDefaultVehicleId;

  bool _manualPermissionOverride = false;
  bool _hasPromptedPermission = false;

  Object? get previewHandle => _cameraSource.previewHandle;

  bool get shouldShowPermissionPrompt =>
      !_manualPermissionOverride &&
      !state.permissionGranted &&
      !state.permissionPermanentlyDenied &&
      !_hasPromptedPermission;

  void markPermissionPrompted() {
    _hasPromptedPermission = true;
  }

  void setMode(EvidenceType mode) {
    state = state.copyWith(mode: mode);
  }

  void configureSceneSession({required bool enabled}) {
    if (state.isSceneSession == enabled) return;
    state = state.copyWith(
      isSceneSession: enabled,
      mode: enabled ? EvidenceType.scene : state.mode,
    );
  }

  Future<SceneSession?> ensureSceneSession() async {
    final repo = _sceneSessionRepository;
    if (repo == null) return null;
    if (state.activeSceneSession != null) {
      return state.activeSceneSession;
    }
    GpsFix? fix;
    try {
      fix = await _cameraSource
          .getCurrentGps()
          .timeout(const Duration(seconds: 4));
    } catch (_) {
      fix = null;
    }

    final result = await repo.createSession(
      ownerUid: ownerUid,
      lat: fix?.lat,
      lng: fix?.lng,
      accuracyM: fix?.accuracyM,
    );

    if (result is Ok<SceneSession> && mounted) {
      final created = result.value;
      state = state.copyWith(activeSceneSession: created);
      final notif = _notificationService;
      if (notif != null) {
        unawaited(
          notif.scheduleForTarget(
            targetId: 'scene:${created.id}',
            deadlineAt: created.createdAt.add(const Duration(days: 7)),
            deepLinkRoute: '/claims/new?sceneId=${created.id}',
          ),
        );
      }
      return created;
    }
    return null;
  }

  Future<void> initializeIfNeeded() async {
    if (_manualPermissionOverride) {
      if (state.permissionGranted && !_cameraSource.isInitialized) {
        await _initHardwareAndGps();
      }
      return;
    }

    final perm = await _cameraSource.checkPermission();
    final granted = perm == CameraPermissionState.granted;
    final permDenied = perm == CameraPermissionState.permanentlyDenied;

    if (!mounted) return;
    state = state.copyWith(
      permissionGranted: granted,
      permissionPermanentlyDenied: permDenied,
      isCameraReady: false,
      clearError: true,
    );

    if (granted) {
      await _initHardwareAndGps();
      if (state.isSceneSession) {
        await ensureSceneSession();
      }
    }
  }

  Future<void> requestPermissionsAndInit() async {
    _manualPermissionOverride = false;
    final perm = await _cameraSource.requestPermission();
    final granted = perm == CameraPermissionState.granted;
    final permDenied = perm == CameraPermissionState.permanentlyDenied;

    if (!mounted) return;
    state = state.copyWith(
      permissionGranted: granted,
      permissionPermanentlyDenied: permDenied,
      clearError: true,
    );

    if (granted) {
      await _initHardwareAndGps();
      if (state.isSceneSession) {
        await ensureSceneSession();
      }
    }
  }

  Future<bool> openSystemSettings() => _cameraSource.openSettings();

  Future<void> onAppPaused() async {
    await _cameraSource.pause();
    if (mounted) {
      state = state.copyWith(isCameraReady: false);
    }
  }

  Future<void> onAppResumed() async {
    if (_manualPermissionOverride) return;
    final perm = await _cameraSource.checkPermission();
    final granted = perm == CameraPermissionState.granted;
    final permDenied = perm == CameraPermissionState.permanentlyDenied;

    if (!mounted) return;
    state = state.copyWith(
      permissionGranted: granted,
      permissionPermanentlyDenied: permDenied,
    );

    if (granted) {
      await _initHardwareAndGps();
    }
  }

  Future<void> _initHardwareAndGps() async {
    try {
      await _cameraSource.initialize();
      if (!mounted) return;
      state = state.copyWith(
        isCameraReady: _cameraSource.isInitialized,
        clearError: true,
      );
      await _refreshBestEffortGps();
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isCameraReady: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> _refreshBestEffortGps() async {
    if (_cameraSource is FakeCameraSource) return;
    final fix = await _cameraSource.getCurrentGps();
    if (!mounted) return;
    final timeLabel = DateFormat('HH:mm').format(_clock.now());
    if (fix != null) {
      state = state.copyWith(
        gpsAccuracyM: fix.accuracyM,
        gpsTimeLabel: timeLabel,
      );
    } else {
      state = state.copyWith(
        clearGpsAccuracy: true,
        gpsTimeLabel: timeLabel,
      );
    }
  }

  Future<void> toggleFlash() async {
    final next = !state.flashEnabled;
    state = state.copyWith(flashEnabled: next);
    await _cameraSource.setFlash(enabled: next);
  }

  void setPermission({required bool granted}) {
    _manualPermissionOverride = true;
    state = state.copyWith(
      permissionGranted: granted,
      permissionPermanentlyDenied: false,
    );
  }

  Future<EvidenceItem> capturePhoto({
    String? vehicleId,
    String? sceneId,
  }) async {
    if (state.isSceneLimitReached) {
      throw StateError('Maximum ${CameraState.maxSceneSessionPhotos} photos');
    }

    state = state.copyWith(isCapturing: true, clearError: true);

    try {
      var resolvedSceneId = sceneId ?? state.activeSceneSession?.id;
      if (state.isSceneSession && resolvedSceneId == null) {
        final session = await ensureSceneSession();
        resolvedSceneId = session?.id;
      }

      final resolvedVehicleId = vehicleId ??
          (_resolveDefaultVehicleId != null
              ? await _resolveDefaultVehicleId()
              : null);

      final result = await _captureFacade.captureAndStore(
        ownerUid: ownerUid,
        type: state.mode,
        vehicleId: resolvedVehicleId,
        sceneId: resolvedSceneId,
      );

      switch (result) {
        case Ok(:final value):
          final updated = [...state.sessionItems, value];
          if (mounted) {
            state = state.copyWith(
              isCapturing: false,
              sessionItems: updated,
              latestItem: value,
              gpsAccuracyM: value.accuracyM ?? state.gpsAccuracyM,
            );
          }
          return value;
        case Err(:final failure):
          if (mounted) {
            state = state.copyWith(
              isCapturing: false,
              errorMessage: failure.code,
            );
          }
          throw StateError('Capture failed: ${failure.code}');
      }
    } catch (e) {
      if (mounted) {
        state = state.copyWith(
          isCapturing: false,
          errorMessage: e.toString(),
        );
      }
      rethrow;
    }
  }

  Future<void> removeSessionItem(String id) async {
    final updated = state.sessionItems.where((i) => i.id != id).toList();
    state = state.copyWith(
      sessionItems: updated,
      latestItem: updated.isNotEmpty ? updated.last : null,
      clearLatestItem: updated.isEmpty,
    );
    await storageRepository.deleteEvidenceItem(id);
  }
}

final cameraSourceProvider = Provider.autoDispose<CameraSource>((ref) {
  final env = ref.watch(appEnvProvider);
  final source = env.useFakes ? FakeCameraSource() : RealCameraSource();
  ref.onDispose(source.dispose);
  return source;
});

final evidenceCaptureFacadeProvider =
    Provider.autoDispose<EvidenceCaptureFacade>((ref) {
  final env = ref.watch(appEnvProvider);
  final cameraSource = ref.watch(cameraSourceProvider);
  final clock = ref.watch(clockProvider);
  if (env.useFakes) {
    return FakeEvidenceCaptureFacade(
      cameraSource: cameraSource,
      storageRepository: ref.watch(storageRepositoryProvider),
      clock: clock,
    );
  }
  return LocalEvidenceCaptureFacade(
    cameraSource: cameraSource,
    db: ref.watch(appDatabaseProvider),
    clock: clock,
  );
});

final cameraControllerProvider =
    StateNotifierProvider.autoDispose<CameraController, CameraState>((ref) {
  final storageRepo = ref.watch(storageRepositoryProvider);
  final cameraSource = ref.watch(cameraSourceProvider);
  final captureFacade = ref.watch(evidenceCaptureFacadeProvider);
  final sceneSessionRepo = ref.watch(sceneSessionRepositoryProvider);
  final notificationService = ref.watch(deadlineNotificationServiceProvider);
  final vehiclesRepo = ref.watch(vehiclesRepositoryProvider);
  final clock = ref.watch(clockProvider);
  final session = ref.watch(sessionProvider);
  return CameraController(
    storageRepository: storageRepo,
    cameraSource: cameraSource,
    evidenceCaptureFacade: captureFacade,
    sceneSessionRepository: sceneSessionRepo,
    notificationService: notificationService,
    clock: clock,
    ownerUid: session.uid,
    resolveDefaultVehicleId: () async {
      final res = await vehiclesRepo.getPrimaryVehicle(ownerUid: session.uid);
      return res.valueOrNull?.id;
    },
  );
});
