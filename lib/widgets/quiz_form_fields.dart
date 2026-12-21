import 'package:flutter/material.dart';

import '../models/level.dart';
import 'create_quiz_theme.dart';

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: CreateQuizColors.text,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.errorText,
    this.maxLines = 1,
    this.suffixIcon,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final int maxLines;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        TextField(
          controller: controller,
          minLines: 1,
          maxLines: maxLines,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            errorMaxLines: 2,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

/// Free text, plus an arrow that lists the languages already in the app.
class LanguageField extends StatelessWidget {
  const LanguageField({
    super.key,
    required this.controller,
    required this.languages,
    this.errorText,
  });

  final TextEditingController controller;
  final List<String> languages;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return LabeledTextField(
      label: 'Langage',
      controller: controller,
      hint: 'Dart, Python, Java…',
      errorText: errorText,
      suffixIcon:
          languages.isEmpty
              ? null
              : PopupMenuButton<String>(
                tooltip: 'Choisir un langage',
                icon: const Icon(Icons.keyboard_arrow_down),
                onSelected: (language) => controller.text = language,
                itemBuilder:
                    (_) => [
                      for (final language in languages)
                        PopupMenuItem(value: language, child: Text(language)),
                    ],
              ),
    );
  }
}

class LevelField extends StatelessWidget {
  const LevelField({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final Level? value;
  final ValueChanged<Level> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Niveau'),
        InputDecorator(
          decoration: InputDecoration(errorText: errorText),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Level>(
              value: value,
              isExpanded: true,
              isDense: true,
              icon: const Icon(Icons.keyboard_arrow_down),
              hint: const Text('Choisir un niveau'),
              items: [
                for (final level in Level.values)
                  DropdownMenuItem(value: level, child: Text(level.label)),
              ],
              onChanged: (level) {
                if (level != null) {
                  onChanged(level);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
