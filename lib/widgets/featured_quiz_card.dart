import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/content_source.dart';
import '../models/level.dart';
import '../models/quiz.dart';
import 'quiz_pill.dart';
import 'tech_logo.dart';

/// Dark, elevated featured quiz card of the home and "Quizzes Found" pages.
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
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.floating,
      ),
      child: Material(
        color: AppColors.featured,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onStart,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF182238), AppColors.featured],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      QuizPill(
                        quiz.language,
                        color: AppColors.primary,
                        background: Colors.white,
                      ),
                      QuizPill(quiz.level.label, background: Colors.white),
                      if (quiz.source == ContentSource.ai)
                        QuizPill(quiz.source.label, background: Colors.white),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TechLogo(language: quiz.language, size: 50),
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
                            fontSize: 26,
                            height: 1.18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    questionCount > 1
                        ? '$questionCount questions'
                        : '$questionCount question',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.surface.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 18),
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
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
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
        CircleAvatar(
          radius: 19,
          backgroundColor: AppColors.softBlue,
          child: Icon(Icons.key_rounded, size: 19, color: AppColors.primary),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Code',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.surface.withValues(alpha: 0.58),
              ),
            ),
            Text(
              code,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
