import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/pp08_offline_sheet.dart';
import 'package:mobile/features/home/application/emergency_cubit.dart';
import 'package:mobile/features/home/application/emergency_providers.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/tow_request/presentation/widgets/pp16_tow_contacting_sheet.dart';

class Dr02EmergencyScreen extends ConsumerWidget {
  const Dr02EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final emergency = ref.watch(emergencyConfigProvider);
    final callLauncher = ref.watch(callLauncherProvider);
    final isOffline = ref.watch(isOfflineProvider);

    return BlocProvider<EmergencyCubit>(
      create: (_) => EmergencyCubit(
        config: emergency,
        callLauncher: callLauncher,
      ),
      child: BlocBuilder<EmergencyCubit, EmergencyState>(
        builder: (context, state) {
          final cubit = context.read<EmergencyCubit>();
          return Scaffold(
            backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.card,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    l10n?.dr02Title ?? 'Emergency help',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [

                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: AppRadius.card,
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFDC2626),
                          size: 24,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            l10n?.dr02DangerAlert ??
                                'If you are in danger, move to safety and '
                                    'call emergency services first.',
                            style: const TextStyle(
                              color: Color(0xFF991B1B),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Row(
                    children: [
                      Expanded(
                        child: _EmergencyCard(
                          title: l10n?.dr02Police ?? 'Police',
                          number: state.config.police,
                          onTap: () => cubit.dialNumber(state.config.police),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _EmergencyCard(
                          title: l10n?.dr02Gendarmerie ?? 'Gendarmerie',
                          number: state.config.gendarmerie,
                          onTap: () =>
                              cubit.dialNumber(state.config.gendarmerie),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _EmergencyCard(
                          title: l10n?.dr02CivilProtection ??
                              'Civil protection',
                          number: state.config.civilProtection,
                          onTap: () =>
                              cubit.dialNumber(state.config.civilProtection),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _EmergencyCard(
                          title: l10n?.dr02Ambulance ?? 'Ambulance',
                          number: state.config.ambulance,
                          onTap: () => cubit.dialNumber(state.config.ambulance),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.card,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.dr02WhatToDoTitle ?? 'What to do now',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.ink,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _ChecklistRow(
                          stepNumber: 1,
                          text: l10n?.dr02ChecklistStep1 ??
                              'Switch on hazard lights and place the '
                                  'warning triangle.',
                          isDone: state.isStepDone(1),
                          onTap: () => cubit.toggleStep(1),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _ChecklistRow(
                          stepNumber: 2,
                          text: l10n?.dr02ChecklistStep2 ??
                              'Check on everyone. Do not move an injured '
                                  'person.',
                          isDone: state.isStepDone(2),
                          onTap: () => cubit.toggleStep(2),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _ChecklistRow(
                          stepNumber: 3,
                          text: l10n?.dr02ChecklistStep3 ??
                              'Take photos of the scene with the app.',
                          isDone: state.isStepDone(3),
                          onTap: () => cubit.toggleStep(3),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _ChecklistRow(
                          stepNumber: 4,
                          text: l10n?.dr02ChecklistStep4 ??
                              'Exchange details and fill in the paper constat '
                                  'together.',
                          isDone: state.isStepDone(4),
                          onTap: () => cubit.toggleStep(4),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _ChecklistRow(
                          stepNumber: 5,
                          text: l10n?.dr02ChecklistStep5 ??
                              'Do not admit fault. Describe only the facts.',
                          isDone: state.isStepDone(5),
                          onTap: () => cubit.toggleStep(5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    label: l10n?.dr02ActionScene ?? 'Take scene photos',
                    onPressed: () =>
                        context.push('/camera?type=scene&scene=1'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: l10n?.dr02ActionTow ?? 'Request a tow',
                    variant: AppButtonVariant.secondary,
                    onPressed: () {
                      if (isOffline) {
                        Pp08OfflineSheet.show(context);
                      } else {
                        Pp16TowContactingSheet.show(context);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
        },
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({
    required this.title,
    required this.number,
    required this.onTap,
  });

  final String title;
  final String number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone_rounded,
                color: Color(0xFFDC2626),
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    number,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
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
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.stepNumber,
    required this.text,
    required this.isDone,
    required this.onTap,
  });

  final int stepNumber;
  final String text;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey('emergency_checklist_step_$stepNumber'),
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDone
                    ? const Color(0xFF16A34A)
                    : const Color(0xFF0F2B48),
                shape: BoxShape.circle,
              ),
              child: isDone
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    )
                  : Text(
                      '$stepNumber',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.35,
                  color: isDone ? AppColors.textSecondary : AppColors.ink,
                  fontWeight: FontWeight.w500,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
