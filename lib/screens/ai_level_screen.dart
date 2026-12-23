import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../models/content_source.dart';
import '../models/level.dart';
import '../models/quiz.dart';
import '../providers/ai_quiz_provider.dart';
import '../providers/quiz_catalog_provider.dart';
import '../providers/quiz_session_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/level_chip.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/qode_button.dart';
import '../widgets/quiz_card.dart';

/// Second step of the AI quiz: choose the level and the number of questions,
/// or replay an AI quiz that is already saved.
class AiLevelScreen extends StatelessWidget {
  const AiLevelScreen({super.key, required this.language});

  final String language;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<QuizCatalogProvider>();
    final savedQuizzes = catalog.aiQuizzes;

    return Scaffold(
      appBar: QodeAppBar(title: Text('Quiz IA – $language')),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        // The first item is the form, the others are the saved quizzes.
        itemCount: savedQuizzes.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _GenerationForm(
              hasSavedQuizzes: savedQuizzes.isNotEmpty,
              onGenerate: () => _generate(context),
            );
          }
          final quiz = savedQuizzes[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: QuizCard(
              quiz: quiz,
              questionCount: catalog.questionCountOf(quiz.id),
              badge: quiz.source.label,
              onTap: () => _startQuiz(context, quiz),
            ),
          );
        },
      ),
    );
  }

  void _generate(BuildContext context) {
    final ai = context.read<AiQuizProvider>();
    // On a double tap, the first tap already started the generation.
    if (!ai.canGenerate) {
      return;
    }
    // Do not wait here: the generating screen follows the progress.
    unawaited(ai.generate());
    Navigator.of(context).pushNamed(AppRoutes.aiGenerating);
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

/// Level chips, question count chips and the generate button.
class _GenerationForm extends StatelessWidget {
  const _GenerationForm({
    required this.hasSavedQuizzes,
    required this.onGenerate,
  });

  final bool hasSavedQuizzes;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final ai = context.watch<AiQuizProvider>();
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Niveau', style: titleStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final level in Level.values)
              LevelChip(
                level: level,
                selected: level == ai.level,
                onTap: () => ai.selectLevel(level),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Nombre de questions', style: titleStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final count in AiQuizProvider.countOptions)
              ChoiceChip(
                label: Text('$count'),
                selected: count == ai.count,
                onSelected: (_) => ai.setCount(count),
              ),
          ],
        ),
        const SizedBox(height: 24),
        QodeButton(
          label: 'Générer un nouveau quiz',
          icon: Icons.auto_awesome_outlined,
          // Disabled until a level is chosen.
          onPressed: ai.canGenerate ? onGenerate : null,
        ),
        const SizedBox(height: 28),
        Text('Quiz IA enregistrés', style: titleStyle),
        const SizedBox(height: 12),
        if (!hasSavedQuizzes)
          const EmptyState(
            message: 'Aucun quiz IA enregistré.',
            icon: Icons.auto_awesome_outlined,
          ),
      ],
    );
  }
}
