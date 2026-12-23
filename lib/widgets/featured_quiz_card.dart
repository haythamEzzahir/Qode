import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/content_source.dart';
import '../models/level.dart';
import '../models/quiz.dart';
import 'quiz_pill.dart';
import 'tech_logo.dart';

/// Dark quiz card of the Figma "home" and "Quizzes Found" frames.
class FeaturedQuizCard extends StatelessWidget {
  const FeaturedQuizCard({
    super.key,
    required this.quiz,
    required this.questionCount,
    required this.onStart,
  });

  final Quiz quiz;
  final int questionCount;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 5),
            blurRadius: 10,
          ),
          BoxShadow(
            color: Color(0x17000000),
            offset: Offset(0, 18),
            blurRadius: 18,
          ),
        ],
      ),
      child: Material(
        color: AppColors.featured,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onStart,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    QuizPill(
                      quiz.language,
                      color: AppColors.accent,
                      background: Colors.white,
                    ),
                    QuizPill(quiz.level.label, background: Colors.white),
                    if (quiz.source == ContentSource.ai)
                      QuizPill(quiz.source.label, background: Colors.white),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TechLogo(language: quiz.language, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        quiz.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontSize: 28,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  questionCount > 1
                      ? '$questionCount questions'
                      : '$questionCount question',
                  style: const TextStyle(
                    color: Color(0xFFF6F6F6),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                // The button goes to a second line when there is no room.
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _QuizCode(quiz.code),
                      FilledButton(
                        onPressed: onStart,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size(64, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Commencer'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizCode extends StatelessWidget {
  const _QuizCode(this.code);

  final String code;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.softBlue,
          child: Icon(Icons.key_rounded, size: 20, color: AppColors.navy),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Code',
              style: TextStyle(
                color: AppColors.pill,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              code,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
