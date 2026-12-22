import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/content_source.dart';
import '../models/level.dart';
import '../models/quiz.dart';
import '../models/quiz_attempt.dart';
import '../providers/history_provider.dart';
import '../providers/quiz_catalog_provider.dart';
import '../providers/quiz_session_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_bottom_bar.dart';

class YourQuizzesScreen extends StatelessWidget {
  const YourQuizzesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<QuizCatalogProvider>();
    final history = context.watch<HistoryProvider>();
    final quizzes = catalog.quizzes;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 78,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vos quiz'),
            const SizedBox(height: 2),
            Text(
              'Retrouvez et gérez vos créations.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
      bottomNavigationBar: QodeBottomBar(
        currentIndex: 1,
        onTabSelected: (index) {
          if (index == 0) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
          } else if (index == 2) {
            Navigator.of(context).pushReplacementNamed(AppRoutes.leaderboard);
          }
        },
        onCreatePressed: () => _openCreateSheet(context),
      ),
      body:
          quizzes.isEmpty
              ? EmptyState(
                message: 'Vous n’avez encore créé aucun quiz.',
                icon: Icons.quiz_outlined,
                actionLabel: 'Créer un quiz',
                onAction:
                    () => Navigator.of(context).pushNamed(AppRoutes.create),
              )
              : GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 440,
                  mainAxisExtent: 206,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                ),
                itemCount: quizzes.length,
                itemBuilder: (context, index) {
                  final quiz = quizzes[index];
                  return _QuizGridTile(
                    quiz: quiz,
                    questionCount: catalog.questionCountOf(quiz.id),
                    attempt: _latestAttemptFor(history, quiz.id),
                    onTap: () => _startQuiz(context, quiz),
                    onResult:
                        (attempt) => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.result, arguments: attempt.id),
                    onManage:
                        () => Navigator.of(context).pushNamed(
                          AppRoutes.manageQuestions,
                          arguments: quiz.id,
                        ),
                  );
                },
              ),
    );
  }

  QuizAttempt? _latestAttemptFor(HistoryProvider history, String quizId) {
    for (final attempt in history.attempts) {
      if (attempt.quizId == quizId) {
        return attempt;
      }
    }
    return null;
  }

  void _startQuiz(BuildContext context, Quiz quiz) {
    final catalog = context.read<QuizCatalogProvider>();
    final questions = catalog.questionsOfQuiz(quiz.id);
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ce quiz ne contient aucune question.')),
      );
      return;
    }
    context.read<QuizSessionProvider>().start(
      quizId: quiz.id,
      quizTitle: quiz.title,
      questions: questions,
    );
    Navigator.of(context).pushNamed(AppRoutes.play);
  }

  Future<void> _openCreateSheet(BuildContext context) {
    return showCreateQuizSheet(
      context,
      onCreateQuiz: () {
        if (context.mounted) {
          Navigator.of(context).pushNamed(AppRoutes.create);
        }
      },
      onAiQuiz: () {
        if (context.mounted) {
          Navigator.of(context).pushNamed(AppRoutes.aiLanguage);
        }
      },
    );
  }
}

class _QuizGridTile extends StatelessWidget {
  const _QuizGridTile({
    required this.quiz,
    required this.questionCount,
    required this.attempt,
    required this.onTap,
    required this.onResult,
    required this.onManage,
  });

  final Quiz quiz;
  final int questionCount;
  final QuizAttempt? attempt;
  final VoidCallback onTap;
  final ValueChanged<QuizAttempt> onResult;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final attemptValue = attempt;
    final questionLabel =
        questionCount > 1
            ? '$questionCount questions'
            : '$questionCount question';
    final visual = _QuizVisual.forLanguage(quiz.language);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            visual.color.withValues(alpha: 0.20),
                            visual.color.withValues(alpha: 0.08),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(visual.icon, color: visual.color, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            quiz.title,
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${quiz.language} • ${quiz.level.label}',
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        quiz.source.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        questionLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    if (attemptValue != null)
                      TextButton.icon(
                        onPressed: () => onResult(attemptValue),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.emoji_events_outlined, size: 18),
                        label: const Text('Résultat'),
                      ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: onManage,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text('Gérer'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizVisual {
  const _QuizVisual(this.icon, this.color);

  final IconData icon;
  final Color color;

  static _QuizVisual forLanguage(String language) {
    switch (language.toLowerCase()) {
      case 'dart':
        return const _QuizVisual(Icons.code_rounded, AppColors.primary);
      case 'python':
        return const _QuizVisual(Icons.terminal_rounded, Color(0xFF14B8A6));
      case 'javascript':
        return const _QuizVisual(Icons.javascript_rounded, Color(0xFFF59E0B));
      case 'java':
        return const _QuizVisual(Icons.coffee_rounded, AppColors.accent);
      default:
        return const _QuizVisual(Icons.quiz_rounded, AppColors.primary);
    }
  }
}
