import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/level.dart';
import '../models/quiz.dart';
import '../providers/quiz_catalog_provider.dart';
import '../providers/quiz_session_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_button.dart';

/// Shows the quiz that matches [code], or a message when the code is unknown.
class QuizFoundScreen extends StatelessWidget {
  const QuizFoundScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<QuizCatalogProvider>();
    final quiz = catalog.findByCode(code);

    return Scaffold(
      appBar: AppBar(
        title: Text(quiz == null ? 'Quiz introuvable' : 'Quiz trouvé'),
      ),
      body: SafeArea(
        child:
            quiz == null
                ? EmptyState(
                  message: 'Aucun quiz ne correspond au code « $code ».',
                  icon: Icons.search_off,
                  actionLabel: 'Essayer un autre code',
                  onAction: () => Navigator.of(context).pop(),
                )
                : _QuizPreview(
                  quiz: quiz,
                  questionCount: catalog.questionCountOf(quiz.id),
                  onStart: () => _startQuiz(context, quiz),
                ),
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

/// Card with the quiz details and the start button.
class _QuizPreview extends StatelessWidget {
  const _QuizPreview({
    required this.quiz,
    required this.questionCount,
    required this.onStart,
  });

  final Quiz quiz;
  final int questionCount;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final questionLabel =
        questionCount > 1
            ? '$questionCount questions'
            : '$questionCount question';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quiz.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                _InfoRow(icon: Icons.code, text: quiz.language),
                _InfoRow(icon: Icons.bar_chart, text: quiz.level.label),
                _InfoRow(icon: Icons.quiz_outlined, text: questionLabel),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        QodeButton(
          label: 'Commencer',
          icon: Icons.play_arrow,
          onPressed: onStart,
        ),
      ],
    );
  }
}

/// An icon followed by a short text.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
