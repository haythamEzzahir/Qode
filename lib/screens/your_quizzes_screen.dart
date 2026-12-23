import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/start_quiz.dart';
import '../models/content_source.dart';
import '../providers/history_provider.dart';
import '../providers/quiz_catalog_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/main_tabs_bar.dart';
import '../widgets/qode_bottom_bar.dart';
import '../widgets/quiz_card.dart';

/// Quizzes the user made, by hand or with AI. Built-in ones are on Home.
class YourQuizzesScreen extends StatelessWidget {
  const YourQuizzesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<QuizCatalogProvider>();
    final history = context.watch<HistoryProvider>();
    final quizzes = catalog.personalQuizzes;

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const MainTabsBar(currentIndex: 1),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Text(
                'Vos quiz',
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(color: AppColors.navy),
              ),
            ),
            Expanded(
              child:
                  quizzes.isEmpty
                      ? SingleChildScrollView(
                        padding: EdgeInsets.only(
                          top: 24,
                          bottom: QodeBottomBar.bottomSpace(context),
                        ),
                        child: EmptyState(
                          message: 'Vous n’avez encore créé aucun quiz.',
                          icon: Icons.quiz_outlined,
                          actionLabel: 'Créer un quiz',
                          onAction:
                              () => Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.create),
                        ),
                      )
                      : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          QodeBottomBar.bottomSpace(context),
                        ),
                        itemCount: quizzes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final quiz = quizzes[index];
                          final attempt = history.latestOf(quiz.id);
                          return QuizCard(
                            quiz: quiz,
                            questionCount: catalog.questionCountOf(quiz.id),
                            badge: quiz.source.label,
                            onTap: () => startQuiz(context, quiz),
                            onResult:
                                attempt == null
                                    ? null
                                    : () => Navigator.of(context).pushNamed(
                                      AppRoutes.result,
                                      arguments: attempt.id,
                                    ),
                            onManage:
                                () => Navigator.of(context).pushNamed(
                                  AppRoutes.manageQuestions,
                                  arguments: quiz.id,
                                ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
