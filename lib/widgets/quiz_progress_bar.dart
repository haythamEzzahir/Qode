import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Barre avec une partie par question, et le texte « Question 2/5 » dessous.
class QuizProgressBar extends StatelessWidget {
  const QuizProgressBar({
    super.key,
    required this.current,
    required this.total,
  });

  /// Numéro de la question actuelle, à partir de 1.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            // Barre remplie jusqu'à la question actuelle.
            LinearProgressIndicator(
              value: total == 0 ? 0 : current / total,
              minHeight: 4,
              borderRadius: BorderRadius.circular(4),
              color: AppColors.primary,
              backgroundColor: AppColors.track,
            ),
            // Petits espaces qui divisent la barre en une partie par question.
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
                                  child: SizedBox(width: 3, height: 4),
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
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
