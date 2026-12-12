import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mobile/core/config/app_env.dart';

class FlagSecureService {
  const FlagSecureService();

  static const MethodChannel _channel =
      MethodChannel('com.accitrack.mobile/flag_secure');

  Future<void> setSecure({required bool secure}) async {
    try {
      final effectiveSecure = secure && !const AppEnv().isProto;
      await _channel.invokeMethod<bool>(
        'setSecure',
        {'secure': effectiveSecure},
      );
    } catch (_) {

    }
  }
}

class FlagSecureScope extends StatefulWidget {
  const FlagSecureScope({
    required this.child,
    super.key,
    this.service = const FlagSecureService(),
  });

  final Widget child;
  final FlagSecureService service;

  @override
  State<FlagSecureScope> createState() => _FlagSecureScopeState();
}

class _FlagSecureScopeState extends State<FlagSecureScope> {
  @override
  void initState() {
    super.initState();
    widget.service.setSecure(secure: true);
  }

  @override
  void dispose() {
    widget.service.setSecure(secure: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
