import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../models/level.dart';
import '../models/question_draft.dart';
import '../providers/quiz_catalog_provider.dart';
import '../widgets/copy_text.dart';
import '../widgets/create_quiz_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_button.dart';
import '../widgets/question_fields.dart';
import '../widgets/quiz_code_bar.dart';
import '../widgets/quiz_sheet_scaffold.dart';

class CreateQuizQuestionScreen extends StatefulWidget {
  const CreateQuizQuestionScreen({super.key, required this.quizId});

  final String quizId;

  @override
  State<CreateQuizQuestionScreen> createState() =>
      _CreateQuizQuestionScreenState();
}

class _CreateQuizQuestionScreenState extends State<CreateQuizQuestionScreen> {
  final _scroll = ScrollController();
  late final QuestionFieldsController _fields;
  late int _index;
  QuestionDraft? _unsavedDraft;
  Map<QuestionField, String> _errors = const {};

  @override
  void initState() {
    super.initState();
    _index = context.read<QuizCatalogProvider>().questionCountOf(widget.quizId);
    _fields = QuestionFieldsController(_newDraft());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _fields.dispose();
    super.dispose();
  }

  /// A new question starts with the language and level of the quiz.
  QuestionDraft _newDraft() {
    final quiz = context.read<QuizCatalogProvider>().findByCode(widget.quizId);
    return QuestionDraft(
      language: quiz?.language ?? '',
      level: quiz?.level ?? Level.beginner,
    );
  }

  /// Adds the question, or updates it when the user came back to it.
  bool _save() {
    final catalog = context.read<QuizCatalogProvider>();
    final questions = catalog.questionsOfQuiz(widget.quizId);
    final isNew = _index >= questions.length;
    final errors =
        isNew
            ? catalog.addQuestion(widget.quizId, _fields.draft)
            : catalog.updateQuestion(questions[_index].id, _fields.draft);

    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Corrigez les champs en rouge.')),
        );
      return false;
    }
    if (isNew) {
      _unsavedDraft = null;
    }
    return true;
  }

  void _show(int index) {
    final questions = context.read<QuizCatalogProvider>().questionsOfQuiz(
      widget.quizId,
    );
    setState(() {
      _index = index;
      _errors = const {};
      _fields.load(
        index < questions.length
            ? QuestionDraft.fromQuestion(questions[index])
            : _unsavedDraft ?? _newDraft(),
      );
    });
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  void _next() {
    if (_save()) {
      _show(_index + 1);
    }
  }

  void _previous() {
    final savedCount = context.read<QuizCatalogProvider>().questionCountOf(
      widget.quizId,
    );
    if (_index >= savedCount) {
      _unsavedDraft = _fields.draft;
    } else if (!_save()) {
      return;
    }
    _show(_index - 1);
  }

  void _finish() {
    final savedCount = context.read<QuizCatalogProvider>().questionCountOf(
      widget.quizId,
    );
    final nothingToSave =
        savedCount > 0 && _index >= savedCount && _fields.isBlank;
    if (nothingToSave || _save()) {
      Navigator.of(
        context,
      ).pushReplacementNamed(AppRoutes.share, arguments: widget.quizId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<QuizCatalogProvider>();
    final quiz = catalog.findByCode(widget.quizId);
    if (quiz == null) {
      return QuizSheetScaffold(
        title: 'Créer un quiz',
        child: EmptyState(
          message: 'Quiz introuvable.',
          actionLabel: 'Retour à l’accueil',
          onAction:
              () => Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
        ),
      );
    }

    final savedCount = catalog.questionCountOf(widget.quizId);

    return QuizSheetScaffold(
      title: 'Créer un quiz',
      child: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QuizCodeBar(
              code: quiz.code,
              onCopy:
                  () => copyText(
                    context,
                    text: quiz.code,
                    successMessage: 'Code copié.',
                  ),
            ),
            _StepBar(current: _index + 1, savedCount: savedCount),
            const SizedBox(height: 16),
            Text(
              'Question ${_index + 1}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: CreateQuizColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              savedCount > 1
                  ? '$savedCount questions enregistrées'
                  : '$savedCount question enregistrée',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            QuestionFields(
              controller: _fields,
              errors: _errors,
              languages: catalog.languages,
              onCorrectChanged:
                  (index) => setState(() => _fields.correctIndex = index),
              onLevelChanged: (level) => setState(() => _fields.level = level),
            ),
            const SizedBox(height: 28),
            QodeButton(label: 'Question suivante', onPressed: _next),
            const SizedBox(height: 12),
            Row(
              children: [
                if (_index > 0) ...[
                  Expanded(
                    child: QodeButton(
                      label: 'Précédente',
                      outlined: true,
                      onPressed: _previous,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: QodeButton(
                    label: 'Terminer',
                    outlined: true,
                    onPressed: _finish,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Ten segments as in Figma, more when the quiz is longer.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.current, required this.savedCount});

  final int current;
  final int savedCount;

  @override
  Widget build(BuildContext context) {
    final total = math.max(10, math.max(current, savedCount));
    return Row(
      children: [
        for (var step = 1; step <= total; step++)
          Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color:
                    step <= current
                        ? CreateQuizColors.link
                        : CreateQuizColors.track,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}
