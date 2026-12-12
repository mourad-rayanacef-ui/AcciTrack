import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final env = ref.watch(appEnvProvider);
  final service = env.useFakes
      ? FakeConnectivityService()
      : DeviceConnectivityService();
  ref.onDispose(service.dispose);
  return service;
});

final isOnlineStreamProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.onConnectivityChanged;
});

final isOnlineProvider = Provider<bool>((ref) {
  final asyncOnline = ref.watch(isOnlineStreamProvider);
  return asyncOnline.valueOrNull ??
      ref.watch(connectivityServiceProvider).isConnected;
});
