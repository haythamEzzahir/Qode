import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../providers/history_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/review_item.dart';

/// N5. Correction built only from the attempt's own copy of its questions, so
/// later catalog edits never change it (BR-05).
class CorrectionScreen extends StatelessWidget {
  const CorrectionScreen({super.key, required this.attemptId});

  final String attemptId;

  @override
  Widget build(BuildContext context) {
    final attempt = context.watch<HistoryProvider>().findById(attemptId);
    if (attempt == null) {
      return Scaffold(
        appBar: QodeAppBar(title: const Text('Correction')),
        body: EmptyState(
          message: 'Cette correction est introuvable.',
          icon: Icons.error_outline,
          actionLabel: 'Retour à l’accueil',
          onAction:
              () => Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
        ),
      );
    }

    final questions = attempt.questions;
    if (questions.isEmpty) {
      return Scaffold(
        appBar: QodeAppBar(title: const Text('Correction')),
        body: const EmptyState(
          message: 'Cette tentative ne contient aucune question.',
          icon: Icons.quiz_outlined,
        ),
      );
    }

    return Scaffold(
      appBar: QodeAppBar(title: const Text('Correction')),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: questions.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12, left: 4),
              child: Text(
                '${attempt.score}/${attempt.total} bonnes réponses',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }
          final questionIndex = index - 1;
          final answers = attempt.answers;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ReviewItem(
              question: questions[questionIndex],
              answer:
                  questionIndex < answers.length
                      ? answers[questionIndex]
                      : null,
              number: index,
            ),
          );
        },
      ),
    );
  }
}
