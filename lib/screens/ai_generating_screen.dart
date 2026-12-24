import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/level.dart';
import '../providers/ai_quiz_provider.dart';
import '../providers/quiz_catalog_provider.dart';
import '../providers/quiz_session_provider.dart';
import '../services/ai_quiz_service.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/qode_button.dart';

/// Dernière étape du quiz IA : attendre les questions, puis ouvrir le quiz.
/// Si la demande n'est pas claire, l'utilisateur répond d'abord à l'IA.
class AiGeneratingScreen extends StatefulWidget {
  const AiGeneratingScreen({super.key});

  @override
  State<AiGeneratingScreen> createState() => _AiGeneratingScreenState();
}

class _AiGeneratingScreenState extends State<AiGeneratingScreen> {
  late final AiQuizProvider _ai;

  /// Vrai dès l'ouverture du quiz, pour ne jamais l'enregistrer deux fois.
  bool _quizOpened = false;

  @override
  void initState() {
    super.initState();
    _ai = context.read<AiQuizProvider>();
    // Appelé à chaque changement du provider.
    _ai.addListener(_openQuizWhenReady);
    // Les questions sont peut-être déjà prêtes. La navigation est interdite
    // pendant la construction : on vérifie juste après la première image.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openQuizWhenReady());
  }

  @override
  void dispose() {
    _ai.removeListener(_openQuizWhenReady);
    super.dispose();
  }

  /// En cas de succès : enregistre le quiz, démarre la session et ouvre le jeu.
  void _openQuizWhenReady() {
    final level = _ai.level;
    final questions = _ai.generatedQuestions;
    if (!mounted || _quizOpened || level == null || questions == null) {
      return;
    }
    _quizOpened = true;

    // Ajoute le quiz au catalogue, puis démarre la session.
    final catalog = context.read<QuizCatalogProvider>();
    final quiz = catalog.addAiQuiz(
      title: _ai.generatedTitle,
      language: questions.first.language,
      level: level,
      questions: questions,
    );
    context.read<QuizSessionProvider>().start(
      quizId: quiz.id,
      quizTitle: quiz.title,
      questions: catalog.questionsOfQuiz(quiz.id),
    );
    // Retire les pages IA : quitter le quiz ramène à l'accueil.
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.play,
      ModalRoute.withName(AppRoutes.home),
    );
  }

  /// Revient à la page précédente.
  void _goBack() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final ai = context.watch<AiQuizProvider>();
    final error = ai.error;
    final clarification = ai.clarification;

    return PopScope(
      // Annule la demande, quelle que soit la façon de quitter la page.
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
                // Trois cas : précision demandée, chargement ou erreur.
                clarification != null
                    ? _ClarificationView(
                      // Chaque nouvelle question commence avec un champ vide.
                      key: ObjectKey(clarification),
                      clarification: clarification,
                      onAnswer: (answer) => unawaited(_ai.answer(answer)),
                      onBack: _goBack,
                    )
                    : error == null
                    ? _LoadingView(
                      details:
                          '${ai.language ?? 'Quiz personnalisé'} • '
                          '${ai.level?.label ?? ''} • '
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

/// Animation de chargement avec un bouton Annuler.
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

/// Question de l'IA : choisir une suggestion ou écrire une réponse.
class _ClarificationView extends StatefulWidget {
  const _ClarificationView({
    super.key,
    required this.clarification,
    required this.onAnswer,
    required this.onBack,
  });

  final AiClarification clarification;
  final ValueChanged<String> onAnswer;
  final VoidCallback onBack;

  @override
  State<_ClarificationView> createState() => _ClarificationViewState();
}

class _ClarificationViewState extends State<_ClarificationView> {
  final TextEditingController _answer = TextEditingController();

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.help_outline_rounded,
          size: 48,
          color: AppColors.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'L’IA a besoin d’une précision',
          style: textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          widget.clarification.question,
          style: textTheme.titleLarge?.copyWith(color: AppColors.navy),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        // Suggestions de l'IA : un appui envoie la réponse.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            for (final suggestion in widget.clarification.suggestions)
              ActionChip(
                label: Text(suggestion),
                onPressed: () => widget.onAnswer(suggestion),
              ),
          ],
        ),
        const SizedBox(height: 16),
        // Réponse libre.
        TextField(
          controller: _answer,
          minLines: 1,
          maxLines: 4,
          maxLength: AiQuizService.maxAnswerLength,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Ou écrivez votre réponse…',
            fillColor: AppColors.surface,
          ),
        ),
        const SizedBox(height: 16),
        // Bouton désactivé tant que la réponse est vide.
        ValueListenableBuilder(
          valueListenable: _answer,
          builder:
              (context, answer, _) => QodeButton(
                label: 'Continuer',
                onPressed:
                    answer.text.trim().isEmpty
                        ? null
                        : () => widget.onAnswer(answer.text),
              ),
        ),
        const SizedBox(height: 12),
        QodeButton(
          label: 'Modifier ma demande',
          outlined: true,
          onPressed: widget.onBack,
        ),
      ],
    );
  }
}

/// Message d'erreur avec les boutons Réessayer et Retour.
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
