import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/content_source.dart';
import '../models/level.dart';
import '../models/question.dart';
import '../providers/history_provider.dart';
import '../providers/quiz_session_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/header_icon_box.dart';
import '../widgets/option_tile.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/qode_button.dart';
import '../widgets/quiz_pill.dart';
import '../widgets/quiz_progress_bar.dart';
import '../widgets/stacked_sheet.dart';
import '../widgets/tech_logo.dart';

/// Plays the quiz stored in [QuizSessionProvider], one question at a time.
class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<QuizSessionProvider>();
    if (session.questions.isEmpty) {
      return const _NoSessionView();
    }

    final index = session.currentIndex;
    final total = session.questions.length;

    // While the quiz is active, back asks for a confirmation first.
    return PopScope(
      canPop: !session.isActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmExit(context);
        }
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(
                title: session.quizTitle ?? '',
                language: session.questions[index].language,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: QuizProgressBar(current: index + 1, total: total),
              ),
              Expanded(
                child: _QuestionView(
                  // A new key per question puts the scroll back to the top.
                  key: ValueKey(index),
                  question: session.questions[index],
                  selectedOption: session.answers[index],
                  onOptionSelected: session.answer,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _NavigationButtons(
          isFirst: index == 0,
          isLast: index == total - 1,
          onPrevious: session.previous,
          onNext: session.next,
          onSubmit: () => _submit(context),
        ),
      ),
    );
  }

  /// Ends the quiz, saves the attempt and opens the result.
  void _submit(BuildContext context) {
    final session = context.read<QuizSessionProvider>();
    // On a double tap, the first tap already ended the session (BR-14).
    if (!session.isActive) {
      return;
    }

    // Every question needs an answer (BR-04).
    final missing = session.unansweredNumbers;
    if (missing.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Questions sans réponse : ${missing.join(', ')}'),
          ),
        );
      // Open the first missing question. Numbers start at 1, indexes at 0.
      session.goTo(missing.first - 1);
      return;
    }

    final attempt = session.submit();
    context.read<HistoryProvider>().add(attempt);
    Navigator.of(
      context,
    ).pushReplacementNamed(AppRoutes.result, arguments: attempt.id);
  }

  Future<void> _confirmExit(BuildContext context) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Quitter le quiz ?',
      message: 'Vos réponses seront perdues.',
      confirmLabel: 'Quitter',
    );
    // The screen may have been closed while the dialog was open.
    if (!confirmed || !context.mounted) {
      return;
    }
    context.read<QuizSessionProvider>().reset();
    Navigator.of(context).pop();
  }
}

/// Quiz title and the close button, which is a back button with a cross.
class _Header extends StatelessWidget {
  const _Header({required this.title, required this.language});

  final String title;
  final String language;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TechLogo(language: language),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.navy,
                  fontSize: 28,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ActionIconTheme(
            data: ActionIconThemeData(
              backButtonIconBuilder:
                  (_) => const HeaderIconBox(icon: Icons.close),
            ),
            child: const BackButton(),
          ),
        ],
      ),
    );
  }
}

/// The question text and its four options.
class _QuestionView extends StatelessWidget {
  const _QuestionView({
    super.key,
    required this.question,
    required this.selectedOption,
    required this.onOptionSelected,
  });

  final Question question;
  final int? selectedOption;
  final ValueChanged<int> onOptionSelected;

  @override
  Widget build(BuildContext context) {
    // Empty for manual questions, a warning for AI questions (BR-08).
    final notice = question.source.notice;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      children: [
        StackedSheet(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (question.language.isNotEmpty)
                    QuizPill(question.language, color: AppColors.accent),
                  QuizPill(question.level.label),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                question.statement,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Color(0xFF3D3D3D),
                  fontSize: 24,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (notice.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(notice, style: Theme.of(context).textTheme.bodySmall),
              ],
              const SizedBox(height: 28),
              for (final (index, option) in question.options.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OptionTile(
                    letter: String.fromCharCode('a'.codeUnitAt(0) + index),
                    text: option,
                    selected: index == selectedOption,
                    onTap: () => onOptionSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Previous and Next buttons. Next becomes "Terminer" on the last question.
class _NavigationButtons extends StatelessWidget {
  const _NavigationButtons({
    required this.isFirst,
    required this.isLast,
    required this.onPrevious,
    required this.onNext,
    required this.onSubmit,
  });

  final bool isFirst;
  final bool isLast;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: QodeButton(
                  label: 'Précédent',
                  outlined: true,
                  // A null callback disables the button.
                  onPressed: isFirst ? null : onPrevious,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: QodeButton(
                  label: isLast ? 'Terminer' : 'Suivant',
                  onPressed: isLast ? onSubmit : onNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when the play route is opened without a started quiz.
class _NoSessionView extends StatelessWidget {
  const _NoSessionView();

  @override
  Widget build(BuildContext context) {
    // Leaving a quiz clears the session while this page is still sliding out.
    // Stay blank then, so the message does not flash on the screen.
    final isClosing = ModalRoute.of(context)?.isCurrent == false;

    return Scaffold(
      appBar: QodeAppBar(),
      body:
          isClosing
              ? null
              : EmptyState(
                message: 'Aucun quiz en cours.',
                icon: Icons.quiz_outlined,
                actionLabel: 'Retour',
                onAction: () => Navigator.of(context).pop(),
              ),
    );
  }
}
