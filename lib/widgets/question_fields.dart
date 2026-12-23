import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/level.dart';
import '../models/question_draft.dart';
import 'quiz_form_fields.dart';

/// Holds what the user is typing. The screen owns it and must dispose it.
class QuestionFieldsController {
  QuestionFieldsController(QuestionDraft draft)
    : options = List.generate(4, (_) => TextEditingController()) {
    load(draft);
  }

  final TextEditingController statement = TextEditingController();
  final List<TextEditingController> options;
  final TextEditingController explanation = TextEditingController();
  final TextEditingController language = TextEditingController();
  int? correctIndex;
  Level level = Level.beginner;

  QuestionDraft get draft => QuestionDraft(
    statement: statement.text,
    options: [for (final option in options) option.text],
    correctIndex: correctIndex,
    explanation: explanation.text,
    language: language.text,
    level: level,
  );

  /// Language and level are pre-filled, so they do not count as typed content.
  bool get isBlank =>
      correctIndex == null &&
      statement.text.trim().isEmpty &&
      explanation.text.trim().isEmpty &&
      options.every((option) => option.text.trim().isEmpty);

  void load(QuestionDraft draft) {
    statement.text = draft.statement;
    for (var i = 0; i < options.length; i++) {
      options[i].text = i < draft.options.length ? draft.options[i] : '';
    }
    explanation.text = draft.explanation;
    language.text = draft.language;
    correctIndex = draft.correctIndex;
    level = draft.level;
  }

  void dispose() {
    statement.dispose();
    for (final option in options) {
      option.dispose();
    }
    explanation.dispose();
    language.dispose();
  }
}

class QuestionFields extends StatelessWidget {
  const QuestionFields({
    super.key,
    required this.controller,
    required this.errors,
    required this.languages,
    required this.onCorrectChanged,
    required this.onLevelChanged,
  });

  final QuestionFieldsController controller;
  final Map<QuestionField, String> errors;
  final List<String> languages;
  final ValueChanged<int> onCorrectChanged;
  final ValueChanged<Level> onLevelChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledTextField(
          label: 'Question du quiz',
          controller: controller.statement,
          hint: 'Que fait le mot-clé final ?',
          errorText: errors[QuestionField.statement],
          maxLines: 4,
        ),
        const SizedBox(height: 20),
        const FieldLabel('Options de réponse'),
        Text(
          'Touchez le cercle de la bonne réponse.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < controller.options.length; i++) ...[
          _OptionField(
            number: i + 1,
            controller: controller.options[i],
            selected: controller.correctIndex == i,
            onSelected: () => onCorrectChanged(i),
          ),
          const SizedBox(height: 12),
        ],
        _ErrorText(errors[QuestionField.options]),
        _ErrorText(errors[QuestionField.correctIndex]),
        const SizedBox(height: 8),
        LabeledTextField(
          label: 'Explication',
          controller: controller.explanation,
          hint: 'Pourquoi cette réponse est correcte',
          errorText: errors[QuestionField.explanation],
          maxLines: 4,
        ),
        const SizedBox(height: 20),
        LanguageField(
          controller: controller.language,
          languages: languages,
          errorText: errors[QuestionField.language],
        ),
        const SizedBox(height: 20),
        LevelField(value: controller.level, onChanged: onLevelChanged),
      ],
    );
  }
}

class _OptionField extends StatelessWidget {
  const _OptionField({
    required this.number,
    required this.controller,
    required this.selected,
    required this.onSelected,
  });

  final int number;
  final TextEditingController controller;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: 'Option $number',
        fillColor: selected ? AppColors.softBlue : null,
        suffixIcon: IconButton(
          onPressed: onSelected,
          isSelected: selected,
          tooltip: 'Bonne réponse : option $number',
          icon: const Icon(
            Icons.radio_button_unchecked,
            color: AppColors.track,
          ),
          selectedIcon: const Icon(
            Icons.check_circle,
            color: AppColors.success,
          ),
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.error),
      ),
    );
  }
}
