import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/quiz.dart';
import '../providers/quiz_catalog_provider.dart';
import '../providers/quiz_session_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/featured_quiz_card.dart';
import '../widgets/quiz_sheet_scaffold.dart';

/// Shows the quiz that matches [code], or a message when the code is unknown.
class QuizFoundScreen extends StatelessWidget {
  const QuizFoundScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<QuizCatalogProvider>();
    final quiz = catalog.findByCode(code);

    return QuizSheetScaffold(
      title: quiz == null ? 'Quiz introuvable' : 'Quiz trouvé !',
      child:
          quiz == null
              ? EmptyState(
                message: 'Aucun quiz ne correspond au code « $code ».',
                icon: Icons.search_off,
                actionLabel: 'Essayer un autre code',
                onAction: () => Navigator.of(context).pop(),
              )
              : ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      code,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FeaturedQuizCard(
                    quiz: quiz,
                    questionCount: catalog.questionCountOf(quiz.id),
                    onStart: () => _startQuiz(context, quiz),
                  ),
                ],
              ),
    );
  }

  void _startQuiz(BuildContext context, Quiz quiz) {
    final questions = context.read<QuizCatalogProvider>().questionsOfQuiz(
      quiz.id,
    );
    // A quiz without questions cannot start (BR-14).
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
}
