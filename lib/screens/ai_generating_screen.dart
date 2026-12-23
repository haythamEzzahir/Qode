import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/level.dart';
import '../providers/ai_quiz_provider.dart';
import '../providers/quiz_catalog_provider.dart';
import '../providers/quiz_session_provider.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/qode_button.dart';

/// Last step of the AI quiz: wait for the questions, then open the quiz.
class AiGeneratingScreen extends StatefulWidget {
  const AiGeneratingScreen({super.key});

  @override
  State<AiGeneratingScreen> createState() => _AiGeneratingScreenState();
}

class _AiGeneratingScreenState extends State<AiGeneratingScreen> {
  late final AiQuizProvider _ai;

  /// Becomes true when the quiz is opened, so it is never saved twice.
  bool _quizOpened = false;

  @override
  void initState() {
    super.initState();
    _ai = context.read<AiQuizProvider>();
    // Called each time the provider changes.
    _ai.addListener(_openQuizWhenReady);
    // The questions may already be there. Navigation is not allowed while the
    // page is being built, so check just after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openQuizWhenReady());
  }

  @override
  void dispose() {
    _ai.removeListener(_openQuizWhenReady);
    super.dispose();
  }

  /// On success: save the quiz, start the session and open the play screen.
  void _openQuizWhenReady() {
    final language = _ai.language;
    final level = _ai.level;
    final questions = _ai.generatedQuestions;
    if (!mounted ||
        _quizOpened ||
        language == null ||
        level == null ||
        questions == null) {
      return;
    }
    _quizOpened = true;

    final catalog = context.read<QuizCatalogProvider>();
    final quiz = catalog.addAiQuiz(
      language: language,
      level: level,
      questions: questions,
    );
    context.read<QuizSessionProvider>().start(
      quizId: quiz.id,
      quizTitle: quiz.title,
      questions: catalog.questionsOfQuiz(quiz.id),
    );
    // Remove the AI pages: leaving the quiz goes back to home.
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.play,
      ModalRoute.withName(AppRoutes.home),
    );
  }

  void _goBack() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final ai = context.watch<AiQuizProvider>();
    final error = ai.error;

    return PopScope(
      // Runs for every way to leave: "Annuler", the arrow, the phone button.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _ai.cancel();
        }
      },
      child: Scaffold(
        appBar: QodeAppBar(title: const Text('Génération du quiz')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child:
                error == null
                    ? _LoadingView(
                      details:
                          '${ai.language ?? ''} • ${ai.level?.label ?? ''} • '
                          '${ai.count} questions',
                      onCancel: _goBack,
                    )
                    : _ErrorView(
                      message: error,
                      onRetry: () => unawaited(_ai.generate()),
                      onBack: _goBack,
                    ),
          ),
        ),
      ),
    );
  }
}

/// Loading animation with a cancel button.
class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.details, required this.onCancel});

  final String details;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 24),
        Text(
          'L’IA prépare vos questions…',
          style: textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(details, style: textTheme.bodySmall, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        QodeButton(label: 'Annuler', outlined: true, onPressed: onCancel),
      ],
    );
  }
}

/// Error message with "retry" and "back" buttons.
class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.error_outline, size: 48, color: AppColors.error),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        QodeButton(label: 'Réessayer', icon: Icons.refresh, onPressed: onRetry),
        const SizedBox(height: 12),
        QodeButton(label: 'Retour', outlined: true, onPressed: onBack),
      ],
    );
  }
}
