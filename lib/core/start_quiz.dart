import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/quiz.dart';
import '../providers/quiz_catalog_provider.dart';
import '../providers/quiz_session_provider.dart';
import 'app_routes.dart';

/// Starts [quiz] and opens the play page. A quiz without questions cannot
/// start (BR-14).
void startQuiz(BuildContext context, Quiz quiz) {
  final questions = context.read<QuizCatalogProvider>().questionsOfQuiz(
    quiz.id,
  );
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
