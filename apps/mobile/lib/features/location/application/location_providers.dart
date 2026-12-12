import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/location/data/repositories/fake_geocoding_repository.dart';
import 'package:mobile/features/location/data/repositories/firebase_geocoding_repository.dart';
import 'package:mobile/features/location/data/sources/geolocator_gps_service.dart';
import 'package:mobile/features/location/domain/entities/picked_location.dart';
import 'package:mobile/features/location/domain/repositories/geocoding_repository.dart';
import 'package:mobile/features/location/domain/services/gps_position_service.dart';

final geocodingRepositoryProvider = Provider<GeocodingRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    return const FakeGeocodingRepository();
  }
  return FirebaseGeocodingRepository(
    functions: FirebaseFunctions.instanceFor(region: AppEnv.functionsRegion),
    deduper: ref.watch(inFlightDeduperProvider),
  );
});

final gpsPositionServiceProvider = Provider<GpsPositionService>((ref) {
  return const GeolocatorGpsService();
});

final class LocationPickerParams extends Equatable {
  const LocationPickerParams({
    this.initialLat = 36.7538,
    this.initialLng = 3.0588,
    this.initialAddress = 'Rue Didouche Mourad, Algiers Centre',
  });

  final double initialLat;
  final double initialLng;
  final String initialAddress;

  @override
  List<Object?> get props => [initialLat, initialLng, initialAddress];
}

final class LocationPickerState extends Equatable {
  const LocationPickerState({
    required this.lat,
    required this.lng,
    required this.address,
    this.accuracyM = 8,
    this.isOffline = false,
    this.isLocatingGps = false,
    this.isGeocoding = false,
    this.hasManualAddress = false,
    this.gpsError,
  });

  final double lat;
  final double lng;
  final String address;
  final double accuracyM;
  final bool isOffline;
  final bool isLocatingGps;
  final bool isGeocoding;
  final bool hasManualAddress;
  final String? gpsError;

  PickedLocation toPickedLocation() => PickedLocation(
        lat: lat,
        lng: lng,
        address: address,
        accuracyM: accuracyM,
        isOfflineFallback: isOffline,
      );

  LocationPickerState copyWith({
    double? lat,
    double? lng,
    String? address,
    double? accuracyM,
    bool? isOffline,
    bool? isLocatingGps,
    bool? isGeocoding,
    bool? hasManualAddress,
    String? gpsError,
    bool clearGpsError = false,
  }) {
    return LocationPickerState(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      address: address ?? this.address,
      accuracyM: accuracyM ?? this.accuracyM,
      isOffline: isOffline ?? this.isOffline,
      isLocatingGps: isLocatingGps ?? this.isLocatingGps,
      isGeocoding: isGeocoding ?? this.isGeocoding,
      hasManualAddress: hasManualAddress ?? this.hasManualAddress,
      gpsError: clearGpsError ? null : (gpsError ?? this.gpsError),
    );
  }

  @override
  List<Object?> get props => [
        lat,
        lng,
        address,
        accuracyM,
        isOffline,
        isLocatingGps,
        isGeocoding,
        hasManualAddress,
        gpsError,
      ];
}

class LocationPickerController extends StateNotifier<LocationPickerState> {
  LocationPickerController({
    required LocationPickerParams params,
    required GeocodingRepository geocodingRepo,
    required GpsPositionService gpsService,
    required bool initialOffline,
    this.debounceDuration = const Duration(milliseconds: 400),
  })  : _geocodingRepo = geocodingRepo,
        _gpsService = gpsService,
        super(
          LocationPickerState(
            lat: params.initialLat,
            lng: params.initialLng,
            address: initialOffline
                ? _coordsLabel(params.initialLat, params.initialLng)
                : params.initialAddress,
            isOffline: initialOffline,
          ),
        );

  final GeocodingRepository _geocodingRepo;
  final GpsPositionService _gpsService;
  final Duration debounceDuration;
  Timer? _debounceTimer;
  int _geocodeSeq = 0;

  static String _coordsLabel(double lat, double lng) =>
      '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';

  void updateOfflineState({required bool offline}) {
    if (state.isOffline == offline) return;
    if (offline) {
      _debounceTimer?.cancel();
      _geocodeSeq += 1;
      state = state.copyWith(
        isOffline: true,
        isGeocoding: false,
        address: state.hasManualAddress
            ? state.address
            : _coordsLabel(state.lat, state.lng),
      );
    } else {
      state = state.copyWith(isOffline: false);
      if (!state.hasManualAddress) {
        _scheduleReverseGeocode(state.lat, state.lng);
      }
    }
  }

  void onMapMoved(double lat, double lng) {
    if ((state.lat - lat).abs() < 0.00001 &&
        (state.lng - lng).abs() < 0.00001) {
      return;
    }

    if (state.isOffline) {
      state = state.copyWith(
        lat: lat,
        lng: lng,
        isGeocoding: false,
        address: state.hasManualAddress
            ? state.address
            : _coordsLabel(lat, lng),
      );
      return;
    }

    state = state.copyWith(lat: lat, lng: lng);
    if (!state.hasManualAddress) {
      _scheduleReverseGeocode(lat, lng);
    }
  }

  void onAddressEdited(String value) {
    final isEmpty = value.trim().isEmpty;
    state = state.copyWith(
      address: value,
      hasManualAddress: !isEmpty,
    );
  }

  Future<bool> locateCurrentPosition() async {
    state = state.copyWith(isLocatingGps: true, clearGpsError: true);
    final result = await _gpsService.getCurrentPosition();

    if (!mounted) return false;

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          lat: value.lat,
          lng: value.lng,
          accuracyM: value.accuracyM,
          isLocatingGps: false,
          hasManualAddress: false,
          address: state.isOffline
              ? _coordsLabel(value.lat, value.lng)
              : state.address,
        );
        if (!state.isOffline) {
          await _runReverseGeocode(value.lat, value.lng);
        }
        return true;

      case Err(:final failure):
        state = state.copyWith(
          isLocatingGps: false,
          gpsError: failure.code,
        );
        return false;
    }
  }

  void _scheduleReverseGeocode(double lat, double lng) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      _runReverseGeocode(lat, lng);
    });
  }

  Future<void> _runReverseGeocode(double lat, double lng) async {
    if (!mounted || state.isOffline) return;
    final reqId = ++_geocodeSeq;
    state = state.copyWith(isGeocoding: true);

    final result = await _geocodingRepo.reverseGeocode(lat: lat, lng: lng);
    if (!mounted || reqId != _geocodeSeq || state.hasManualAddress) {
      if (mounted && state.isGeocoding) {
        state = state.copyWith(isGeocoding: false);
      }
      return;
    }

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(address: value, isGeocoding: false);
      case Err():
        state = state.copyWith(
          address: _coordsLabel(lat, lng),
          isGeocoding: false,
        );
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

final locationPickerControllerProvider = StateNotifierProvider.autoDispose
    .family<LocationPickerController, LocationPickerState,
        LocationPickerParams>(
  (ref, params) {
    final isOffline = !ref.watch(isOnlineProvider);
    final controller = LocationPickerController(
      params: params,
      geocodingRepo: ref.watch(geocodingRepositoryProvider),
      gpsService: ref.watch(gpsPositionServiceProvider),
      initialOffline: isOffline,
    );
    ref.listen<bool>(isOnlineProvider, (_, online) {
      controller.updateOfflineState(offline: !online);
    });
    return controller;
  },
);
