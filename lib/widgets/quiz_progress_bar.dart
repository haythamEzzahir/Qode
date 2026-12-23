import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Shows "Question 2/5" with a bar below it.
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
        Text(
          'Question $current/$total',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: total == 0 ? 0 : current / total,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          color: AppColors.primary,
          backgroundColor: AppColors.border,
        ),
      ],
    );
  }
}
