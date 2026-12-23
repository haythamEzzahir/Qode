import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/content_source.dart';
import '../models/question.dart';

/// One corrected question: statement, chosen answer, right answer and
/// explanation, plus the AI notice for generated questions (BR-08).
class ReviewItem extends StatelessWidget {
  const ReviewItem({
    super.key,
    required this.question,
    required this.answer,
    required this.number,
  });

  final Question question;
  final int? answer;
  final int number;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final chosen = _optionAt(answer);
    final correct = _optionAt(question.correctIndex);
    final isCorrect = chosen != null && answer == question.correctIndex;
    final notice = question.source.notice;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCorrect
                      ? Icons.check_circle_rounded
                      : Icons.highlight_off_rounded,
                  color: isCorrect ? AppColors.success : AppColors.error,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Question $number',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (notice.isNotEmpty) _AiNotice(text: notice),
              ],
            ),
            const SizedBox(height: 10),
            Text(question.statement, style: textTheme.titleMedium),
            const SizedBox(height: 12),
            _AnswerLine(
              label: 'Votre réponse',
              value: chosen ?? 'Sans réponse',
              color: isCorrect ? AppColors.success : AppColors.error,
            ),
            if (!isCorrect) ...[
              const SizedBox(height: 6),
              _AnswerLine(
                label: 'Bonne réponse',
                value: correct ?? '—',
                color: AppColors.success,
              ),
            ],
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.field,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Explication : ',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: question.explanation),
                  ],
                ),
                style: textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _optionAt(int? index) {
    if (index == null || index < 0 || index >= question.options.length) {
      return null;
    }
    return question.options[index];
  }
}

class _AnswerLine extends StatelessWidget {
  const _AnswerLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label : ',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          TextSpan(
            text: value,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _AiNotice extends StatelessWidget {
  const _AiNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.softBlue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
