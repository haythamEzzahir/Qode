import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../models/level.dart';
import '../providers/quiz_catalog_provider.dart';
import '../widgets/create_quiz_theme.dart';
import '../widgets/qode_button.dart';
import '../widgets/quiz_code_bar.dart';
import '../widgets/quiz_form_fields.dart';
import '../widgets/quiz_sheet_scaffold.dart';

class CreateQuizDetailsScreen extends StatefulWidget {
  const CreateQuizDetailsScreen({super.key});

  @override
  State<CreateQuizDetailsScreen> createState() =>
      _CreateQuizDetailsScreenState();
}

class _CreateQuizDetailsScreenState extends State<CreateQuizDetailsScreen> {
  final _title = TextEditingController();
  final _language = TextEditingController();
  Level? _level;
  Map<QuizField, String> _errors = const {};

  @override
  void dispose() {
    _title.dispose();
    _language.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final result = context.read<QuizCatalogProvider>().addQuiz(
      title: _title.text,
      language: _language.text,
      level: _level,
    );
    setState(() => _errors = result.errors);

    final quiz = result.quiz;
    if (quiz == null) {
      return;
    }
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.createQuestion, arguments: quiz.id);

    // The quiz now exists: coming back here must not create a second one.
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return QuizSheetScaffold(
      title: 'Créer un quiz',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const QuizCodeBar(code: 'Code automatique'),
            const Divider(height: 1, color: CreateQuizColors.track),
            const SizedBox(height: 24),
            LabeledTextField(
              label: 'Nom du quiz',
              controller: _title,
              hint: 'Les bases de Dart',
              errorText: _errors[QuizField.title],
            ),
            const SizedBox(height: 20),
            LanguageField(
              controller: _language,
              languages: context.watch<QuizCatalogProvider>().languages,
              errorText: _errors[QuizField.language],
            ),
            const SizedBox(height: 20),
            LevelField(
              value: _level,
              errorText: _errors[QuizField.level],
              onChanged: (level) => setState(() => _level = level),
            ),
            const SizedBox(height: 32),
            QodeButton(label: 'Continuer', onPressed: _continue),
          ],
        ),
      ),
    );
  }
}
