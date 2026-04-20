import 'package:flutter/material.dart';

class StepProgressIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String> stepLabels;

  const StepProgressIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.stepLabels,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: List.generate(totalSteps * 2 - 1, (index) {
        if (index.isOdd) {
          // Connector line
          final stepBefore = index ~/ 2;
          final isCompleted = stepBefore < currentStep;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1),
                color: isCompleted
                    ? theme.primaryColor
                    : theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
          );
        }

        // Step dot + label
        final step = index ~/ 2;
        final isActive = step == currentStep;
        final isCompleted = step < currentStep;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              width: isActive ? 28 : 20,
              height: isActive ? 28 : 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? theme.primaryColor
                    : isActive
                        ? theme.primaryColor.withValues(alpha: 0.15)
                        : Colors.transparent,
                border: Border.all(
                  color: isCompleted || isActive
                      ? theme.primaryColor
                      : theme.colorScheme.outline.withValues(alpha: 0.3),
                  width: isActive ? 2.5 : 1.5,
                ),
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 13)
                    : isActive
                        ? Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.primaryColor,
                            ),
                          )
                        : Text(
                            '${step + 1}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color:
                                  theme.colorScheme.outline.withValues(alpha: 0.5),
                            ),
                          ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              stepLabels[step],
              style: TextStyle(
                fontSize: 9,
                fontWeight: isActive || isCompleted
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: isActive
                    ? theme.primaryColor
                    : isCompleted
                        ? theme.primaryColor.withValues(alpha: 0.7)
                        : theme.colorScheme.outline.withValues(alpha: 0.5),
              ),
            ),
          ],
        );
      }),
    );
  }
}