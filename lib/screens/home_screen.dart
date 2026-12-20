import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../models/content_source.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(greeting),
        actions: [
          IconButton(
            tooltip: 'Historique',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.history),
          ),
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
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
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('Quiz à la une', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          if (featured == null)
            const EmptyState(
              message: 'Aucun quiz disponible pour le moment.',
              icon: Icons.quiz_outlined,
            )
          else
            QuizCard(
              quiz: featured,
              questionCount: catalog.questionCountOf(featured.id),
              badge: featured.source.label,
              onTap: () => _startQuiz(context, featured),
            ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Vos quiz',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: QodeButton(
                  label: 'Code quiz',
                  icon: Icons.key_outlined,
                  outlined: true,
                  onPressed:
                      () => Navigator.of(context).pushNamed(AppRoutes.join),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: QodeButton(
                  label: 'Quiz IA',
                  icon: Icons.auto_awesome_outlined,
                  onPressed:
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
