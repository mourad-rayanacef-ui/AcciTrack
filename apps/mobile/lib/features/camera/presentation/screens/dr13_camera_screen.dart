import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart' as cam;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/notifications/notification_permission_sheet.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/features/camera/application/camera_providers.dart';
import 'package:mobile/features/camera/presentation/widgets/pp04_photo_preview_sheet.dart';
import 'package:mobile/features/camera/presentation/widgets/pp06_permission_sheet.dart';
import 'package:mobile/features/camera/presentation/widgets/scene_capture_done_sheet.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

class Dr13CameraScreen extends ConsumerStatefulWidget {
  const Dr13CameraScreen({
    super.key,
    this.initialMode = EvidenceType.plate,
    this.isSceneSession = false,
  });

  final EvidenceType initialMode;
  final bool isSceneSession;

  @override
  ConsumerState<Dr13CameraScreen> createState() => _Dr13CameraScreenState();
}

class _Dr13CameraScreenState extends ConsumerState<Dr13CameraScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _initCamera());
  }

  Future<void> _initCamera() async {
    if (!mounted) return;
    final ctrl = ref.read(cameraControllerProvider.notifier);
    if (widget.isSceneSession) {
      ctrl.configureSceneSession(enabled: true);
    } else if (widget.initialMode != ref.read(cameraControllerProvider).mode) {
      ctrl.setMode(widget.initialMode);
    }
    await ctrl.initializeIfNeeded();
    if (!mounted) return;
    if (ctrl.shouldShowPermissionPrompt) {
      ctrl.markPermissionPrompted();
      await Pp06PermissionSheet.show(
        context,
        onAllow: ctrl.requestPermissionsAndInit,
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final ctrl = ref.read(cameraControllerProvider.notifier);
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(ctrl.onAppPaused());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(ctrl.onAppResumed());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(SystemChrome.setPreferredOrientations(const []));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cameraState = ref.watch(cameraControllerProvider);
    final cameraCtrl = ref.read(cameraControllerProvider.notifier);
    final isOffline = ref.watch(isOfflineProvider);
    final l10n = AppLocalizations.of(context);
    final previewHandle = cameraCtrl.previewHandle;

    return Scaffold(
      backgroundColor: const Color(0xFF0B1524),
      body: SafeArea(
        child: Column(
          children: [
            if (isOffline)
              OfflineBanner(
                message: l10n?.dr13OfflineBanner ??
                    'Offline mode: photos are saved locally to My Storage',
              ),

            _TopCameraBar(
              title: _getModeTitle(cameraState.mode, l10n),
              subtitle: cameraState.isSceneSession
                  ? '${cameraState.sessionItems.length} / '
                      '${CameraState.maxSceneSessionPhotos}'
                  : (cameraState.sessionItems.isEmpty
                      ? (l10n?.dr13PhotoRequired ?? '1 photo required')
                      : (l10n?.dr13PhotosCaptured(
                            cameraState.sessionItems.length,
                          ) ??
                          '${cameraState.sessionItems.length} photos')),
              flashEnabled: cameraState.flashEnabled,
              onClose: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home');
                }
              },
              onToggleFlash: cameraCtrl.toggleFlash,
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ModePill(
                    label: l10n?.dr13ModePlate ?? 'Plate',
                    isSelected: cameraState.mode == EvidenceType.plate,
                    onTap: () => cameraCtrl.setMode(EvidenceType.plate),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _ModePill(
                    label: l10n?.dr13ModeScene ?? 'Scene',
                    isSelected: cameraState.mode == EvidenceType.scene,
                    onTap: () => cameraCtrl.setMode(EvidenceType.scene),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _ModePill(
                    label: l10n?.dr13ModeDocument ?? 'Document',
                    isSelected: cameraState.mode == EvidenceType.document,
                    onTap: () => cameraCtrl.setMode(EvidenceType.document),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _ModePill(
                    label: l10n?.dr13ModeOther ?? 'Other',
                    isSelected: cameraState.mode == EvidenceType.damage,
                    onTap: () => cameraCtrl.setMode(EvidenceType.damage),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (previewHandle is cam.CameraController &&
                      previewHandle.value.isInitialized)
                    RepaintBoundary(
                      child: ClipRect(
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: previewHandle.value.previewSize?.height ?? 1,
                            height: previewHandle.value.previewSize?.width ?? 1,
                            child: cam.CameraPreview(previewHandle),
                          ),
                        ),
                      ),
                    ),

                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: AspectRatio(
                        aspectRatio:
                            cameraState.mode == EvidenceType.plate ? 1.8 : 1.2,
                        child: CustomPaint(
                          painter: const _ReticlePainter(),
                          child: Container(),
                        ),
                      ),
                    ),
                  ),

                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 140),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getGuideText(cameraState.mode, l10n),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    left: AppSpacing.lg,
                    right: AppSpacing.lg,
                    bottom: AppSpacing.md,
                    child: Row(
                      children: [
                        if (cameraState.mode == EvidenceType.plate)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n?.dr13ExpectedPlate ?? 'Expected',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                PlateBadge(
                                  plateNumber: cameraState.expectedPlate,
                                ),
                              ],
                            ),
                          ),
                        const Spacer(),
                        _GpsStatusPill(
                          accuracyM: cameraState.gpsAccuracyM,
                          timeLabel: cameraState.gpsTimeLabel,
                          unavailableLabel:
                              l10n?.dr13GpsUnavailable ?? 'GPS unavailable',
                        ),
                      ],
                    ),
                  ),

                  if (cameraState.isCapturing)
                    const ColoredBox(
                      color: Colors.black54,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.blue,
                        ),
                      ),
                    ),

                  if (!cameraState.permissionGranted)
                    _PermissionDeniedOverlay(
                      permanentlyDenied:
                          cameraState.permissionPermanentlyDenied,
                      l10n: l10n,
                      onGrantPressed: () {
                        Pp06PermissionSheet.show(
                          context,
                          onAllow: () async {
                            await cameraCtrl.requestPermissionsAndInit();
                            if (!mounted) return;
                            if (!ref
                                .read(cameraControllerProvider)
                                .permissionGranted) {

                            }
                          },
                        );
                      },
                      onOpenSettings: cameraCtrl.openSystemSettings,
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _LastShotThumbnail(
                    latestItem: cameraState.latestItem,
                    onTap: cameraState.latestItem != null
                        ? () => _showPreview(
                              context,
                              cameraState,
                              cameraCtrl,
                              cameraState.latestItem!,
                            )
                        : null,
                  ),

                  GestureDetector(
                    key: const Key('camera_shutter_button'),
                    onTap: cameraState.isCapturing
                        ? null
                        : () => _handleShutter(
                              context,
                              cameraState,
                              cameraCtrl,
                            ),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 4,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 66,
                          height: 66,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (cameraState.sessionItems.isNotEmpty)
                    ElevatedButton(
                      key: const Key('camera_use_button'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () => _handleDoneOrUse(
                        context,
                        cameraState,
                      ),
                      child: Text(
                        cameraState.isSceneSession
                            ? '${l10n?.dr13Done ?? 'Done'} '
                                '(${cameraState.sessionItems.length})'
                            : (l10n?.dr13UseCount(
                                  cameraState.sessionItems.length,
                                ) ??
                                'Use ${cameraState.sessionItems.length}'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    )
                  else
                    const SizedBox(width: 56),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: Color(0xFF94A3B8),
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n?.dr13FooterNotice ??
                          'Photos can only be taken here. Time and place are '
                              'added automatically and cannot be edited.',
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDoneOrUse(
    BuildContext context,
    CameraState cameraState,
  ) async {
    if (!cameraState.isSceneSession) {
      final ids = cameraState.sessionItems.map((i) => i.id).toList();
      if (context.canPop()) {
        context.pop(ids);
      } else {
        context.go('/storage');
      }
      return;
    }

    final action = await SceneCaptureDoneSheet.show(
      context,
      photoCount: cameraState.sessionItems.length,
      session: cameraState.activeSceneSession,
    );
    if (!context.mounted) return;

    if (action != null && !ref.read(appEnvProvider).isProto) {
      await maybeRequestDeadlineNotificationPermission(
        context,
        ref.read(deadlineNotificationServiceProvider),
      );
      if (!context.mounted) return;
    }

    if (action == SceneCaptureDoneAction.startClaimNow) {
      final sessionId = cameraState.activeSceneSession?.id;
      final target = sessionId != null
          ? '/claims/new?sceneId=$sessionId'
          : '/claims/new';
      context.pushReplacement(target);
    } else if (action == SceneCaptureDoneAction.later) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    }
  }

  Future<void> _handleShutter(
    BuildContext context,
    CameraState cameraState,
    CameraController cameraCtrl,
  ) async {
    if (cameraState.isSceneLimitReached) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.dr13SceneLimitReached ??
                'Maximum 20 photos per scene session',
          ),
        ),
      );
      return;
    }
    if (!cameraState.permissionGranted) {
      await Pp06PermissionSheet.show(
        context,
        onAllow: cameraCtrl.requestPermissionsAndInit,
      );
      return;
    }

    try {
      final newItem = await cameraCtrl.capturePhoto();
      if (!context.mounted) return;
      final updatedState = ref.read(cameraControllerProvider);
      await _showPreview(context, updatedState, cameraCtrl, newItem);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Capture failed: $e')),
      );
    }
  }

  Future<void> _showPreview(
    BuildContext context,
    CameraState cameraState,
    CameraController cameraCtrl,
    EvidenceItem item,
  ) async {
    final total = cameraState.sessionItems.length;
    final idx = cameraState.sessionItems.indexWhere((e) => e.id == item.id);
    await Pp04PhotoPreviewSheet.show(
      context,
      item: item,
      expectedPlate: cameraState.expectedPlate,
      photoIndex: idx >= 0 ? idx + 1 : 1,
      photoTotal: total > 0 ? total : 1,
      onRetake: () => cameraCtrl.removeSessionItem(item.id),
      onUsePhoto: () {},
    );
  }

  String _getModeTitle(EvidenceType mode, AppLocalizations? l10n) {
    switch (mode) {
      case EvidenceType.plate:
        return l10n?.dr13TitlePlate ?? 'Plate close-up';
      case EvidenceType.scene:
        return l10n?.dr13TitleScene ?? 'Scene overview';
      case EvidenceType.document:
        return l10n?.dr13TitleDocument ?? 'Document photo';
      case EvidenceType.damage:
      case EvidenceType.otherParty:
      case EvidenceType.constat:
      case EvidenceType.other:
        return l10n?.dr13TitleOther ?? 'Other photo';
    }
  }

  String _getGuideText(EvidenceType mode, AppLocalizations? l10n) {
    switch (mode) {
      case EvidenceType.plate:
        return l10n?.dr13PlateGuideText ??
            'Fit the whole plate inside the frame';
      case EvidenceType.document:
        return l10n?.dr13DocGuideText ??
            'Align document edges inside guidelines';
      case EvidenceType.scene:
        return l10n?.dr13SceneGuideText ??
            'Capture the accident scene and road context';
      case EvidenceType.damage:
      case EvidenceType.otherParty:
      case EvidenceType.constat:
      case EvidenceType.other:
        return l10n?.dr13OtherGuideText ??
            'Fit damage area clearly inside guidelines';
    }
  }
}

class _TopCameraBar extends StatelessWidget {
  const _TopCameraBar({
    required this.title,
    required this.subtitle,
    required this.flashEnabled,
    required this.onClose,
    required this.onToggleFlash,
  });

  final String title;
  final String subtitle;
  final bool flashEnabled;
  final VoidCallback onClose;
  final VoidCallback onToggleFlash;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onToggleFlash,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: flashEnabled
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFF1E293B),
                shape: BoxShape.circle,
              ),
              child: Icon(
                flashEnabled ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                color: flashEnabled ? Colors.black : Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GpsStatusPill extends StatelessWidget {
  const _GpsStatusPill({
    required this.accuracyM,
    required this.timeLabel,
    required this.unavailableLabel,
  });

  final double? accuracyM;
  final String timeLabel;
  final String unavailableLabel;

  @override
  Widget build(BuildContext context) {
    final hasGps = accuracyM != null;
    final label = hasGps
        ? 'GPS ±${accuracyM!.round()} m · $timeLabel'
        : '$unavailableLabel · $timeLabel';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.circle,
            color: hasGps ? const Color(0xFF22C55E) : const Color(0xFFF59E0B),
            size: 8,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionDeniedOverlay extends StatelessWidget {
  const _PermissionDeniedOverlay({
    required this.permanentlyDenied,
    required this.l10n,
    required this.onGrantPressed,
    required this.onOpenSettings,
  });

  final bool permanentlyDenied;
  final AppLocalizations? l10n;
  final VoidCallback onGrantPressed;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0B1524).withOpacity(0.95),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                size: 48,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n?.errorPermissionDenied ?? 'Camera permission required',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              if (permanentlyDenied) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n?.dr13PermissionPermanentlyDenied ??
                      'Camera access is disabled in system settings. '
                          'Enable it to take photos.',
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: Colors.white,
                ),
                onPressed: onGrantPressed,
                child: Text(
                  l10n?.dr13PermissionButton ?? 'Grant Camera Permissions',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF334155)),
                ),
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: Text(l10n?.dr13OpenSettings ?? 'Open Settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LastShotThumbnail extends StatelessWidget {
  const _LastShotThumbnail({
    required this.latestItem,
    required this.onTap,
  });

  final EvidenceItem? latestItem;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (latestItem?.imageBytes != null) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          latestItem!.imageBytes!,
          fit: BoxFit.cover,
        ),
      );
    } else if (latestItem != null &&
        latestItem!.thumbPath.isNotEmpty &&
        File(latestItem!.thumbPath).existsSync()) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(latestItem!.thumbPath),
          cacheWidth: 168,
          fit: BoxFit.cover,
        ),
      );
    } else {
      content = const Icon(
        Icons.image_outlined,
        color: Color(0xFF64748B),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFF334155),
            width: 1.5,
          ),
        ),
        child: content,
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? const Color(0xFF0F2A4A)
                : const Color(0xFF94A3B8),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  const _ReticlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const cornerLength = 24.0;
    const cornerRadius = 8.0;

    final topLeft = Path()
      ..moveTo(0, cornerLength)
      ..lineTo(0, cornerRadius)
      ..arcToPoint(
        const Offset(cornerRadius, 0),
        radius: const Radius.circular(cornerRadius),
      )
      ..lineTo(cornerLength, 0);
    canvas.drawPath(topLeft, paint);

    final topRight = Path()
      ..moveTo(size.width - cornerLength, 0)
      ..lineTo(size.width - cornerRadius, 0)
      ..arcToPoint(
        Offset(size.width, cornerRadius),
        radius: const Radius.circular(cornerRadius),
      )
      ..lineTo(size.width, cornerLength);
    canvas.drawPath(topRight, paint);

    final bottomLeft = Path()
      ..moveTo(0, size.height - cornerLength)
      ..lineTo(0, size.height - cornerRadius)
      ..arcToPoint(
        Offset(cornerRadius, size.height),
        radius: const Radius.circular(cornerRadius),
      )
      ..lineTo(cornerLength, size.height);
    canvas.drawPath(bottomLeft, paint);

    final bottomRight = Path()
      ..moveTo(size.width - cornerLength, size.height)
      ..lineTo(size.width - cornerRadius, size.height)
      ..arcToPoint(
        Offset(size.width, size.height - cornerRadius),
        radius: const Radius.circular(cornerRadius),
      )
      ..lineTo(size.width, size.height - cornerLength);
    canvas.drawPath(bottomRight, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
