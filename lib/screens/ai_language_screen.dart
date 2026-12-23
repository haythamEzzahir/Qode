import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../data/technologies.dart';
import '../providers/ai_quiz_provider.dart';
import '../widgets/language_option_card.dart';
import '../widgets/qode_app_bar.dart';

/// First step of the AI quiz: choose a programming language.
class AiLanguageScreen extends StatelessWidget {
  const AiLanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = context.watch<AiQuizProvider>().language;

    return Scaffold(
      appBar: QodeAppBar(title: const Text('Choisissez un langage')),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        // As many columns as possible, each one at most 200 pixels wide.
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisExtent: 128,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: technologies.length,
        itemBuilder: (context, index) {
          final language = technologies[index];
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
