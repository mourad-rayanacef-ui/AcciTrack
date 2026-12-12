import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/home/application/emergency_providers.dart';

final class EmergencyState extends Equatable {
  const EmergencyState({
    required this.config,
    this.completedSteps = const <int>{},
    this.lastDialedNumber,
  });

  final EmergencyConfig config;

  final Set<int> completedSteps;

  final String? lastDialedNumber;

  int get completedCount => completedSteps.length;

  bool isStepDone(int stepNumber) => completedSteps.contains(stepNumber);

  EmergencyState copyWith({
    Set<int>? completedSteps,
    String? lastDialedNumber,
  }) {
    return EmergencyState(
      config: config,
      completedSteps: completedSteps ?? this.completedSteps,
      lastDialedNumber: lastDialedNumber ?? this.lastDialedNumber,
    );
  }

  @override
  List<Object?> get props => [config, completedSteps, lastDialedNumber];
}

final class EmergencyCubit extends Cubit<EmergencyState> {
  EmergencyCubit({
    required EmergencyConfig config,
    required CallLauncher callLauncher,
  })  : _callLauncher = callLauncher,
        super(EmergencyState(config: config));

  final CallLauncher _callLauncher;

  void toggleStep(int stepNumber) {
    final next = Set<int>.of(state.completedSteps);
    if (!next.add(stepNumber)) {
      next.remove(stepNumber);
    }
    emit(state.copyWith(completedSteps: Set<int>.unmodifiable(next)));
  }

  void resetChecklist() {
    emit(state.copyWith(completedSteps: const <int>{}));
  }

  void dialNumber(String number) {
    _callLauncher(number);
    emit(state.copyWith(lastDialedNumber: number));
  }
}
