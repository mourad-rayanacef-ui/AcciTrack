import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

abstract interface class ConnectivityService {

  Stream<bool> get onConnectivityChanged;

  Future<bool> checkConnected();

  bool get isConnected;

  bool get isOnWifi => true;

  void dispose();
}

class DeviceConnectivityService implements ConnectivityService {
  DeviceConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity() {
    _subscription = _connectivity.onConnectivityChanged.listen(_handleUpdate);
  }

  final Connectivity _connectivity;
  late final StreamSubscription<List<ConnectivityResult>> _subscription;
  final _controller = StreamController<bool>.broadcast();
  bool _isConnected = true;
  bool _isOnWifi = true;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  @override
  bool get isConnected => _isConnected;

  @override
  bool get isOnWifi => _isOnWifi;

  @override
  Future<bool> checkConnected() async {
    final results = await _connectivity.checkConnectivity();
    _handleUpdate(results);
    return _isConnected;
  }

  void _handleUpdate(List<ConnectivityResult> results) {
    final connected = results.any((r) => r != ConnectivityResult.none);
    _isOnWifi = results.any(
      (r) =>
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.ethernet,
    );
    if (_isConnected != connected) {
      _isConnected = connected;
      _controller.add(connected);
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    _controller.close();
  }
}

class FakeConnectivityService implements ConnectivityService {
  FakeConnectivityService({
    bool initialConnected = true,
    bool initialOnWifi = true,
  })  : _isConnected = initialConnected,
        _isOnWifi = initialOnWifi;

  final _controller = StreamController<bool>.broadcast();
  bool _isConnected;
  bool _isOnWifi;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  @override
  bool get isConnected => _isConnected;

  @override
  bool get isOnWifi => _isOnWifi;

  @override
  Future<bool> checkConnected() async => _isConnected;

  void setConnected({required bool connected, bool? onWifi}) {
    if (onWifi != null) {
      _isOnWifi = onWifi;
    }
    if (_isConnected != connected) {
      _isConnected = connected;
      _controller.add(connected);
    }
  }

  @override
  void dispose() {
    _controller.close();
  }
}
