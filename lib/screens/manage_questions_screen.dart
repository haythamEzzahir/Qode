import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../models/question.dart';
import '../providers/quiz_catalog_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/create_quiz_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_button.dart';
import '../widgets/question_tile.dart';
import '../widgets/quiz_sheet_scaffold.dart';
import '../widgets/tech_logo.dart';

class ManageQuestionsScreen extends StatelessWidget {
  const ManageQuestionsScreen({super.key, required this.quizId});

  final String quizId;

  void _openForm(BuildContext context, {String? questionId}) {
    Navigator.of(context).pushNamed(
      AppRoutes.questionForm,
      arguments: QuestionFormArgs(quizId: quizId, questionId: questionId),
    );
  }

  Future<void> _delete(BuildContext context, Question question) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Supprimer la question ?',
      message: question.statement,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    final removed = context.read<QuizCatalogProvider>().removeQuestion(
      quizId,
      question.id,
    );
    if (removed) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Question supprimée.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<QuizCatalogProvider>();
    final quiz = catalog.findByCode(quizId);
    if (quiz == null) {
      return QuizSheetScaffold(
        title: 'Gérer les questions',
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

    final questions = catalog.questionsOfQuiz(quizId);

    return QuizSheetScaffold(
      title: 'Gérer les questions',
      action: HeaderIconButton(
        icon: Icons.share_outlined,
        onPressed:
            () => Navigator.of(
              context,
            ).pushNamed(AppRoutes.share, arguments: quizId),
        tooltip: 'Partager le quiz',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                TechLogo(language: quiz.language),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    quiz.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: CreateQuizColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              questions.length > 1
                  ? '${questions.length} questions'
                  : '${questions.length} question',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child:
                questions.isEmpty
                    ? EmptyState(
                      message: 'Ce quiz ne contient aucune question.',
                      icon: Icons.quiz_outlined,
                      actionLabel: 'Ajouter une question',
                      onAction: () => _openForm(context),
                    )
                    : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      itemCount: questions.length,
                      itemBuilder: (context, index) {
                        final question = questions[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: QuestionTile(
                            key: ValueKey(question.id),
                            question: question,
                            onEdit:
                                () =>
                                    _openForm(context, questionId: question.id),
                            onDelete: () => _delete(context, question),
                          ),
                        );
                      },
                    ),
          ),
          if (questions.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: QodeButton(
                  label: 'Ajouter une question',
                  icon: Icons.add,
                  onPressed: () => _openForm(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
