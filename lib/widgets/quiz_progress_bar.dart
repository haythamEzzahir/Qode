import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Shows "Question 2/5" below a segmented progress bar.
class QuizProgressBar extends StatelessWidget {
  const QuizProgressBar({
    super.key,
    required this.current,
    required this.total,
  });

  /// Number of the current question, starting at 1.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            LinearProgressIndicator(
              value: total == 0 ? 0 : current / total,
              minHeight: 5,
              borderRadius: BorderRadius.circular(4),
              color: AppColors.primary,
              backgroundColor: AppColors.track,
            ),
            // Small gaps that cut the bar into one part per question.
            Positioned.fill(
              child: Row(
                children: [
                  for (var part = 1; part <= total; part++)
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child:
                            part == total
                                ? null
                                : const ColoredBox(
                                  color: AppColors.background,
                                  child: SizedBox(width: 3, height: 5),
                                ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Question $current/$total',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
