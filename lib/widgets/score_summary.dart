import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Score ring: rounded percent in the center, `score/total` below (BR-03).
class ScoreSummary extends StatelessWidget {
  const ScoreSummary({
    super.key,
    required this.score,
    required this.total,
    required this.percent,
  });

  final int score;
  final int total;
  final double percent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ratio = (percent / 100).clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 160,
          height: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: ratio,
                  strokeWidth: 12,
                  strokeCap: StrokeCap.round,
                  color: _ringColor,
                  backgroundColor: AppColors.border,
                ),
              ),
              Text(
                '${percent.round()} %',
                style: textTheme.headlineMedium?.copyWith(fontSize: 34),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '$score/$total',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          score > 1 ? 'bonnes réponses' : 'bonne réponse',
          style: textTheme.bodySmall,
        ),
      ],
    );
  }

  Color get _ringColor {
    if (percent >= 80) {
      return AppColors.success;
    }
    if (percent >= 50) {
      return AppColors.primary;
    }
    return AppColors.accent;
  }
}
