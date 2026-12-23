import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/start_quiz.dart';
import '../providers/ai_quiz_provider.dart';
import '../providers/history_provider.dart';
import '../providers/quiz_catalog_provider.dart';
import '../widgets/action_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/quiz_card.dart';
import '../widgets/tech_logo.dart';

/// Built-in quizzes of one technology, from the easiest to the hardest.
class TechnologyScreen extends StatelessWidget {
  const TechnologyScreen({super.key, required this.technology});

  final String technology;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<QuizCatalogProvider>();
    final history = context.watch<HistoryProvider>();
    final quizzes = catalog.builtInQuizzesOf(technology);

    if (quizzes.isEmpty) {
      return Scaffold(
        appBar: QodeAppBar(),
        body: const EmptyState(
          message: 'Aucun quiz pour cette technologie.',
          icon: Icons.quiz_outlined,
        ),
      );
    }

    return Scaffold(
      appBar: QodeAppBar(),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Row(
              children: [
                TechLogo(language: technology, size: 72),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        technology,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: AppColors.navy, fontSize: 32),
                      ),
                      Text(
                        'Choisissez votre niveau',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            for (final quiz in quizzes) ...[
              QuizCard(
                quiz: quiz,
                questionCount: catalog.questionCountOf(quiz.id),
                onTap: () => startQuiz(context, quiz),
                onResult: switch (history.latestOf(quiz.id)) {
                  null => null,
                  final attempt =>
                    () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.result, arguments: attempt.id),
                },
              ),
              const SizedBox(height: 12),
            ],
            ActionTile(
              icon: Icons.auto_awesome_rounded,
              title: 'Quiz IA',
              subtitle: 'Générer un autre quiz $technology',
              color: AppColors.softBlue,
              onTap: () {
                context.read<AiQuizProvider>().selectLanguage(technology);
                Navigator.of(
                  context,
                ).pushNamed(AppRoutes.aiLevel, arguments: technology);
              },
            ),
          ],
        ),
      ),
    );
  }
}
