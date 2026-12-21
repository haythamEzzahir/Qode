import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../models/content_source.dart';
import '../models/question.dart';
import '../models/question_draft.dart';
import '../providers/quiz_catalog_provider.dart';
import '../widgets/create_quiz_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_button.dart';
import '../widgets/question_fields.dart';
import '../widgets/quiz_sheet_scaffold.dart';

class QuestionFormScreen extends StatefulWidget {
  const QuestionFormScreen({super.key, required this.args});

  final QuestionFormArgs args;

  @override
  State<QuestionFormScreen> createState() => _QuestionFormScreenState();
}

class _QuestionFormScreenState extends State<QuestionFormScreen> {
  late final QuestionFieldsController _fields;
  Question? _question;
  bool _isKnown = false;
  Map<QuestionField, String> _errors = const {};

  bool get _isEditing => widget.args.questionId != null;

  @override
  void initState() {
    super.initState();
    final catalog = context.read<QuizCatalogProvider>();
    final quiz = catalog.findByCode(widget.args.quizId);
    final questionId = widget.args.questionId;
    final question =
        questionId == null ? null : catalog.findQuestionById(questionId);

    _question = question;
    _isKnown = quiz != null && (questionId == null || question != null);

    var draft = const QuestionDraft();
    if (question != null) {
      draft = QuestionDraft.fromQuestion(question);
    } else if (quiz != null) {
      draft = QuestionDraft(language: quiz.language, level: quiz.level);
    }
    _fields = QuestionFieldsController(draft);
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    final catalog = context.read<QuizCatalogProvider>();
    final questionId = widget.args.questionId;
    final errors =
        questionId == null
            ? catalog.addQuestion(widget.args.quizId, _fields.draft)
            : catalog.updateQuestion(questionId, _fields.draft);

    if (errors.isEmpty) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _errors = errors);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Corrigez les champs en rouge.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEditing ? 'Modifier la question' : 'Ajouter une question';
    if (!_isKnown) {
      return QuizSheetScaffold(
        title: title,
        child: EmptyState(
          message: _isEditing ? 'Question introuvable.' : 'Quiz introuvable.',
          actionLabel: 'Retour à l’accueil',
          onAction:
              () => Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
        ),
      );
    }

    final notice = _question?.source.notice ?? '';

    return QuizSheetScaffold(
      title: title,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (notice.isNotEmpty) ...[
              Text(
                notice,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: CreateQuizColors.button,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
            ],
            QuestionFields(
              controller: _fields,
              errors: _errors,
              languages: context.watch<QuizCatalogProvider>().languages,
              onCorrectChanged:
                  (index) => setState(() => _fields.correctIndex = index),
              onLevelChanged: (level) => setState(() => _fields.level = level),
            ),
            const SizedBox(height: 28),
            QodeButton(label: 'Enregistrer', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
