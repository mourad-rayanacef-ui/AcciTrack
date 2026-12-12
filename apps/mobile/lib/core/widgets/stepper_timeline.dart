import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class StepperTimeline extends StatelessWidget {
  const StepperTimeline({
    required this.totalSteps,
    required this.currentStep,
    super.key,
    this.stepTitles,
  });

  final int totalSteps;
  final int currentStep;
  final List<String>? stepTitles;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: List.generate(totalSteps, (index) {
          final isCompleted = index < currentStep;
          final isCurrent = index == currentStep;
          final isLast = index == totalSteps - 1;

          final color = isCompleted
              ? AppColors.success
              : (isCurrent ? AppColors.blue : AppColors.border);

          return Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isCurrent || isCompleted ? color : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isCurrent
                                ? Colors.white
                                : AppColors.textMuted,
                          ),
                        ),
                ),
              ),
              if (!isLast)
                Container(
                  width: 24,
                  height: 2,
                  color: isCompleted ? AppColors.success : AppColors.border,
                ),
            ],
          );
        }),
      ),
    );
  }
}
