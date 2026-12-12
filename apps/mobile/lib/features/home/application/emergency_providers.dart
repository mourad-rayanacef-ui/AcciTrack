import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyConfig extends Equatable {
  const EmergencyConfig({
    required this.police,
    required this.gendarmerie,
    required this.civilProtection,
    required this.ambulance,
  });

  final String police;
  final String gendarmerie;
  final String civilProtection;
  final String ambulance;

  @override
  List<Object?> get props => [police, gendarmerie, civilProtection, ambulance];
}

final emergencyConfigProvider = Provider<EmergencyConfig>((ref) {
  return const EmergencyConfig(
    police: '17',
    gendarmerie: '1055',
    civilProtection: '14',
    ambulance: '115',
  );
});

typedef CallLauncher = void Function(String number);

final callLauncherProvider = Provider<CallLauncher>((ref) {
  final env = ref.watch(appEnvProvider);
  return (String number) {
    if (env.isProto) {
      return;
    }
    unawaited(launchUrl(Uri(scheme: 'tel', path: number)));
  };
});
