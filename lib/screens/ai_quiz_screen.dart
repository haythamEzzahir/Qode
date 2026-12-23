import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/start_quiz.dart';
import '../data/technologies.dart';
import '../models/content_source.dart';
import '../models/level.dart';
import '../providers/ai_quiz_provider.dart';
import '../providers/quiz_catalog_provider.dart';
import '../services/ai_quiz_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/level_chip.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/qode_button.dart';
import '../widgets/quiz_card.dart';
import '../widgets/tech_logo.dart';

/// The user describes a quiz in their own words, or picks a language, then
/// chooses the level and the number of questions (BR-13). Saved AI quizzes can
/// be played again below.
class AiQuizScreen extends StatefulWidget {
  const AiQuizScreen({super.key, this.language});

  /// Language already selected when the page opens, or null.
  final String? language;

  @override
  State<AiQuizScreen> createState() => _AiQuizScreenState();
}

class _AiQuizScreenState extends State<AiQuizScreen> {
  static const Map<String, String> _ideas = {
    'Boucles en Python':
        'Les boucles for et while en Python, avec des exemples de code',
    'Classes en Java': 'Les classes, les objets et l’héritage en Java',
    'Jointures SQL': 'Les jointures SQL, avec des requêtes à comprendre',
    'Bases de Git': 'Les commandes Git : commit, branches et fusion',
  };

  final TextEditingController _prompt = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Providers cannot notify during a build: start clean just after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<AiQuizProvider>()
        ..reset()
        ..selectLanguage(widget.language);
    });
  }

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  void _useIdea(String idea) {
    _prompt.value = TextEditingValue(
      text: idea,
      selection: TextSelection.collapsed(offset: idea.length),
    );
    context.read<AiQuizProvider>()
      ..setPrompt(idea)
      // Each idea already names its language.
      ..selectLanguage(null);
  }

  void _generate() {
    final ai = context.read<AiQuizProvider>();
    // On a double tap, the first tap already started the generation.
    if (!ai.canGenerate) {
      return;
    }
    FocusScope.of(context).unfocus();
    // Do not wait here: the generating screen follows the progress.
    unawaited(ai.generate());
    Navigator.of(context).pushNamed(AppRoutes.aiGenerating);
  }

  @override
  Widget build(BuildContext context) {
    final ai = context.watch<AiQuizProvider>();
    final catalog = context.watch<QuizCatalogProvider>();
    final savedQuizzes = catalog.aiQuizzes;
    final textTheme = Theme.of(context).textTheme;

    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: textTheme.titleMedium),
    );

    return Scaffold(
      appBar: QodeAppBar(title: const Text('Quiz IA')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Que voulez-vous réviser ?',
              style: textTheme.headlineSmall?.copyWith(color: AppColors.navy),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _prompt,
              minLines: 4,
              maxLines: 8,
              maxLength: AiQuizService.maxPromptLength,
              textCapitalization: TextCapitalization.sentences,
              onChanged: ai.setPrompt,
              decoration: const InputDecoration(
                hintText:
                    'Décrivez votre quiz : le sujet, ce que vous trouvez '
                    'difficile, le type de questions…',
                hintMaxLines: 4,
                fillColor: AppColors.surface,
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final MapEntry(key: label, value: idea) in _ideas.entries)
                  ActionChip(
                    avatar: const Icon(
                      Icons.lightbulb_outline_rounded,
                      color: AppColors.primary,
                    ),
                    label: Text(label),
                    onPressed: () => _useIdea(idea),
                  ),
              ],
            ),
            title('Langage (facultatif)'),
            Wrap(
              spacing: 8,
              children: [
                for (final technology in technologies)
                  ChoiceChip(
                    avatar: TechLogo(language: technology, size: 24),
                    showCheckmark: false,
                    label: Text(technology),
                    selected: technology == ai.language,
                    onSelected:
                        (selected) =>
                            ai.selectLanguage(selected ? technology : null),
                  ),
              ],
            ),
            title('Niveau'),
            Wrap(
              spacing: 8,
              children: [
                for (final level in Level.values)
                  LevelChip(
                    level: level,
                    selected: level == ai.level,
                    onTap: () => ai.selectLevel(level),
                  ),
              ],
            ),
            title('Nombre de questions'),
            Wrap(
              spacing: 8,
              children: [
                for (final count in AiQuizProvider.countOptions)
                  ChoiceChip(
                    label: Text('$count'),
                    selected: count == ai.count,
                    onSelected: (_) => ai.setCount(count),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            QodeButton(
              label: 'Générer mon quiz',
              icon: Icons.auto_awesome_outlined,
              onPressed: ai.canGenerate ? _generate : null,
            ),
            if (_missing(ai) case final missing?) ...[
              const SizedBox(height: 8),
              Text(
                missing,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ],
            title('Quiz IA enregistrés'),
            if (savedQuizzes.isEmpty)
              const EmptyState(
                message: 'Aucun quiz IA enregistré.',
                icon: Icons.auto_awesome_outlined,
              ),
            for (final quiz in savedQuizzes)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: QuizCard(
                  quiz: quiz,
                  questionCount: catalog.questionCountOf(quiz.id),
                  badge: quiz.source.label,
                  onTap: () => startQuiz(context, quiz),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Explains why the button is disabled, or null when nothing is missing.
  static String? _missing(AiQuizProvider ai) {
    if (ai.language == null && ai.prompt.trim().isEmpty) {
      return 'Décrivez votre quiz ou choisissez un langage.';
    }
    return ai.level == null ? 'Choisissez un niveau.' : null;
  }
}
