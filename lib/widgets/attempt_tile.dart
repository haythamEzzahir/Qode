import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/level.dart';
import '../models/quiz_attempt.dart';

/// One history row: language, level, date and score (BR-15).
class AttemptTile extends StatelessWidget {
  const AttemptTile({super.key, required this.attempt, required this.onTap});

  final QuizAttempt attempt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  '${attempt.percent.round()} %',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_title, style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(_formatDate(attempt.date), style: textTheme.bodySmall),
                  ],
                ),
              ),
              Text(
                '${attempt.score}/${attempt.total}',
                style: textTheme.titleMedium,
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  String get _title {
    final language = attempt.language.isEmpty ? 'Quiz' : attempt.language;
    final level = attempt.level;
    return level == null ? language : '$language – ${level.label}';
  }
}

/// `21/12/2026 à 09:05`, without adding a date formatting dependency.
String _formatDate(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(date.day)}/${two(date.month)}/${date.year} '
      'à ${two(date.hour)}:${two(date.minute)}';
}
