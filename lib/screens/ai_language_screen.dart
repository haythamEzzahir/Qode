import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../providers/ai_quiz_provider.dart';
import '../widgets/language_option_card.dart';

/// First step of the AI quiz: choose a programming language.
class AiLanguageScreen extends StatelessWidget {
  const AiLanguageScreen({super.key});

  static const List<String> _languages = [
    'Dart',
    'Python',
    'Java',
    'JavaScript',
    'C',
    'C++',
    'PHP',
    'SQL',
  ];

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = context.watch<AiQuizProvider>().language;

    return Scaffold(
      appBar: AppBar(title: const Text('Choisissez un langage')),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        // As many columns as possible, each one at most 200 pixels wide.
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisExtent: 120,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: _languages.length,
        itemBuilder: (context, index) {
          final language = _languages[index];
          return LanguageOptionCard(
            language: language,
            selected: language == selectedLanguage,
            onTap: () => _selectLanguage(context, language),
          );
        },
      ),
    );
  }

  void _selectLanguage(BuildContext context, String language) {
    context.read<AiQuizProvider>().selectLanguage(language);
    Navigator.of(context).pushNamed(AppRoutes.aiLevel, arguments: language);
  }
}
