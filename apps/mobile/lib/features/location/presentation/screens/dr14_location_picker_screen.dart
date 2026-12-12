import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/location/application/location_providers.dart';
import 'package:mobile/features/location/presentation/widgets/map_preview.dart';

class Dr14LocationPickerScreen extends ConsumerStatefulWidget {
  const Dr14LocationPickerScreen({
    this.initialLat = 36.7538,
    this.initialLng = 3.0588,
    this.initialAddress = 'Rue Didouche Mourad, Algiers Centre',
    super.key,
  });

  final double initialLat;
  final double initialLng;
  final String initialAddress;

  @override
  ConsumerState<Dr14LocationPickerScreen> createState() =>
      _Dr14LocationPickerScreenState();
}

class _Dr14LocationPickerScreenState
    extends ConsumerState<Dr14LocationPickerScreen> {
  late final MapController _mapController;
  late final TextEditingController _addressController;
  late final LocationPickerParams _params;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _params = LocationPickerParams(
      initialLat: widget.initialLat,
      initialLng: widget.initialLng,
      initialAddress: widget.initialAddress,
    );
    final initialState = ref.read(locationPickerControllerProvider(_params));
    _addressController = TextEditingController(text: initialState.address);
  }

  @override
  void dispose() {
    _addressController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _confirm(LocationPickerState pickerState) {
    final result = pickerState.toPickedLocation().toPayload();
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop(result);
    } else {
      Navigator.of(context).maybePop(result);
    }
  }

  Future<void> _recenter() async {
    final ok = await ref
        .read(locationPickerControllerProvider(_params).notifier)
        .locateCurrentPosition();
    if (!mounted) return;
    final current = ref.read(locationPickerControllerProvider(_params));
    if (ok) {
      ref.read(mapPreviewProvider).moveTo(
            lat: current.lat,
            lng: current.lng,
            mapController: _mapController,
          );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)?.errorLocationUnavailable ??
                'Unable to read GPS location',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pickerState = ref.watch(locationPickerControllerProvider(_params));
    final controller =
        ref.read(locationPickerControllerProvider(_params).notifier);
    final mapPreview = ref.watch(mapPreviewProvider);

    ref.listen<LocationPickerState>(
      locationPickerControllerProvider(_params),
      (prev, next) {
        if (prev?.address != next.address &&
            _addressController.text != next.address) {
          _addressController.text = next.address;
          _addressController.selection = TextSelection.fromPosition(
            TextPosition(offset: next.address.length),
          );
        }
      },
    );

    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final roundedAccuracy = pickerState.accuracyM.round();

    return Scaffold(
      backgroundColor: const Color(0xFFE8ECEF),
      body: Stack(
        children: [

          mapPreview.buildPreview(
            lat: pickerState.lat,
            lng: pickerState.lng,
            mapController: _mapController,
            onCenterChanged: controller.onMapMoved,
          ),

          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 120),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: Icon(
                        Icons.location_on,
                        size: 48,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: topPadding + 12,
            left: 16,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              elevation: 2,
              shadowColor: Colors.black26,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () {
                  if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                    context.pop();
                  } else {
                    Navigator.of(context).maybePop();
                  }
                },
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.chevron_left,
                    color: AppColors.ink,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: topPadding + 14,
            left: 72,
            right: 16,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  l10n?.dr14DragPin ?? 'Drag the map to place the pin',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 265 + bottomPadding,
            right: 16,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 3,
              shadowColor: Colors.black26,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: pickerState.isLocatingGps ? null : _recenter,
                child: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: pickerState.isLocatingGps
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          Icons.my_location,
                          color: Color(0xFF2563EB),
                          size: 24,
                        ),
                ),
              ),
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                bottomPadding + AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          l10n?.dr14Title ?? 'Accident location',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: pickerState.isOffline
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          pickerState.isOffline
                              ? 'Offline · coordinates only'
                              : (l10n?.dr14GpsAccuracyPill(roundedAccuracy) ??
                                  'GPS ±$roundedAccuracy m'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: pickerState.isOffline
                                ? const Color(0xFFB45309)
                                : const Color(0xFF166534),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${pickerState.lat.toStringAsFixed(4)}° N, '
                    '${pickerState.lng.toStringAsFixed(4)}° E',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(
                    children: [
                      Text(
                        l10n?.dr14Address ?? 'Address',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      if (pickerState.isGeocoding) ...[
                        const SizedBox(width: AppSpacing.xs),
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 1.5),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: const Color(0xFF2563EB),
                        width: 1.5,
                      ),
                    ),
                    child: TextField(
                      controller: _addressController,
                      onChanged: controller.onAddressEdited,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.ink,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    pickerState.isOffline
                        ? 'Offline mode keeps coordinates. '
                            'You can type details manually.'
                        : (l10n?.dr14Suggested ??
                            'Suggested from the map. You can edit it.'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  AppButton(
                    label: l10n?.dr14UseLocation ?? 'Use this location',
                    onPressed: () => _confirm(
                      ref.read(locationPickerControllerProvider(_params)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
