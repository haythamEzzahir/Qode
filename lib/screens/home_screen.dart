import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/content_source.dart';
import '../models/level.dart';
import '../models/quiz.dart';
import '../models/quiz_attempt.dart';
import '../providers/auth_provider.dart';
import '../providers/history_provider.dart';
import '../providers/quiz_catalog_provider.dart';
import '../providers/quiz_session_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_bottom_bar.dart';
import '../widgets/qode_button.dart';
import '../widgets/quiz_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final catalog = context.watch<QuizCatalogProvider>();
    final history = context.watch<HistoryProvider>();
    final quizzes = catalog.quizzes;
    final featured = catalog.featuredQuiz;
    final name = auth.currentUser?.name.trim();
    final greeting =
        name == null || name.isEmpty ? 'Bonjour' : 'Bonjour, $name';
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 78,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(greeting, style: theme.textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(
              'Prêt à défier vos connaissances ?',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          _CircleAction(
            icon: Icons.history,
            tooltip: 'Historique',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.history),
          ),
          const SizedBox(width: 8),
          _CircleAction(
            icon: Icons.logout,
            tooltip: 'Se déconnecter',
            onTap: () => _logout(context),
          ),
          const SizedBox(width: 16),
        ],
      ),
      bottomNavigationBar: QodeBottomBar(
        currentIndex: 0,
        onTabSelected: (index) {
          if (index == 1) {
            Navigator.of(context).pushNamed(AppRoutes.yourQuizzes);
          } else if (index == 2) {
            Navigator.of(context).pushNamed(AppRoutes.leaderboard);
          }
        },
        onCreatePressed: () => _openCreateSheet(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        children: [
          Row(
            children: [
              Text('Quiz à la une', style: theme.textTheme.titleLarge),
              const Spacer(),
              const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.accent,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (featured == null)
            const EmptyState(
              message: 'Aucun quiz disponible pour le moment.',
              icon: Icons.quiz_outlined,
            )
          else
            _FeaturedQuizCard(
              quiz: featured,
              questionCount: catalog.questionCountOf(featured.id),
              badge: featured.source.label,
              onTap: () => _startQuiz(context, featured),
            ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: Text('Vos quiz', style: theme.textTheme.titleLarge),
              ),
              TextButton(
                onPressed:
                    () =>
                        Navigator.of(context).pushNamed(AppRoutes.yourQuizzes),
                child: const Text('Tout voir'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (quizzes.isEmpty)
            const EmptyState(
              message: 'Aucun quiz pour le moment.',
              icon: Icons.quiz_outlined,
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: quizzes.length,
              itemBuilder: (context, index) {
                final quiz = quizzes[index];
                final attempt = _latestAttemptFor(history, quiz.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      QuizCard(
                        quiz: quiz,
                        questionCount: catalog.questionCountOf(quiz.id),
                        badge: quiz.source.label,
                        onTap: () => _startQuiz(context, quiz),
                      ),
                      if (attempt != null) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: QodeButton(
                            label: 'Résultat',
                            icon: Icons.emoji_events_outlined,
                            outlined: true,
                            expanded: false,
                            onPressed:
                                () => Navigator.of(context).pushNamed(
                                  AppRoutes.result,
                                  arguments: attempt.id,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _HomeActionTile(
                  icon: Icons.key_rounded,
                  color: AppColors.primary,
                  label: 'Code quiz',
                  subtitle: 'Rejoindre',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.join),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HomeActionTile(
                  icon: Icons.auto_awesome_rounded,
                  color: AppColors.accent,
                  label: 'Quiz IA',
                  subtitle: 'Générer',
                  onTap:
                      () =>
                          Navigator.of(context).pushNamed(AppRoutes.aiLanguage),
                ),
              ),
            ],
          ),
        ],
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

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    if (!context.mounted) {
      return;
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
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

class _FeaturedQuizCard extends StatelessWidget {
  const _FeaturedQuizCard({
    required this.quiz,
    required this.questionCount,
    required this.badge,
    required this.onTap,
  });

  final Quiz quiz;
  final int questionCount;
  final String badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final questionLabel =
        questionCount > 1
            ? '$questionCount questions'
            : '$questionCount question';
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Material(
          color: AppColors.navy,
          child: InkWell(
            onTap: onTap,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF191D42), Color(0xFF303D9A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 9,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accent,
                          Color(0xFF9A6BFF),
                          AppColors.primary,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 14,
                                    color: AppColors.accent,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'À la une',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                badge,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          quiz.title,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.code_rounded,
                              size: 17,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '${quiz.language} • ${quiz.level.label}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                questionLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Spacer(),
                            QodeButton(
                              label: 'Commencer',
                              icon: Icons.play_arrow_rounded,
                              expanded: false,
                              onPressed: onTap,
                            ),
                          ],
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

class _HomeActionTile extends StatelessWidget {
  const _HomeActionTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 23),
                ),
                const SizedBox(height: 14),
                Text(
                  label,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Icon(icon, size: 20, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
