import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_routes.dart';
import '../models/level.dart';
import '../models/quiz.dart';
import '../providers/quiz_catalog_provider.dart';
import '../widgets/copy_text.dart';
import '../widgets/create_quiz_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_button.dart';
import '../widgets/quiz_pill.dart';
import '../widgets/stacked_sheet.dart';
import '../widgets/tech_logo.dart';

class ShareQuizScreen extends StatelessWidget {
  const ShareQuizScreen({super.key, required this.quizId});

  final String quizId;

  static String inviteLink(String code) => 'https://qode.app/q/$code';

  void _goHome(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
  }

  Future<void> _share(BuildContext context, Quiz quiz) async {
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    String? message;
    try {
      final result = await Share.share(
        'Rejoins mon quiz « ${quiz.title} » sur Qode !\n'
        'Code : ${quiz.code}\n'
        '${inviteLink(quiz.code)}',
        subject: quiz.title,
        // Needed on iPad, where the share menu opens next to an area.
        sharePositionOrigin:
            box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      );
      if (result.status == ShareResultStatus.success) {
        message = 'Quiz partagé.';
      }
    } catch (_) {
      message = 'Partage impossible. Copiez le lien à la place.';
    }
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizCatalogProvider>().findByCode(quizId);

    return CreateQuizTheme(
      child: Scaffold(
        backgroundColor: CreateQuizColors.header,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: HeaderIconButton(
                    icon: Icons.close,
                    tooltip: 'Fermer',
                    onPressed: () => _goHome(context),
                  ),
                ),
              ),
              Expanded(
                child:
                    quiz == null
                        ? EmptyState(
                          message: 'Quiz introuvable.',
                          actionLabel: 'Retour à l’accueil',
                          onAction: () => _goHome(context),
                        )
                        : Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: _ShareCard(
                              quiz: quiz,
                              onShare: () => _share(context, quiz),
                              onHome: () => _goHome(context),
                            ),
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareCard extends StatelessWidget {
  const _ShareCard({
    required this.quiz,
    required this.onShare,
    required this.onHome,
  });

  final Quiz quiz;
  final VoidCallback onShare;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final link = ShareQuizScreen.inviteLink(quiz.code);

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 78),
          child: StackedSheet(
            padding: const EdgeInsets.fromLTRB(20, 86, 20, 16),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    QuizPill(quiz.language, color: CreateQuizColors.badge),
                    QuizPill(quiz.level.label),
                  ],
                ),
                const SizedBox(height: 12),
                TechLogo(language: quiz.language, size: 56),
                const SizedBox(height: 8),
                Text(
                  quiz.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: CreateQuizColors.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                _CopyRow(
                  label: 'Code',
                  value: quiz.code,
                  tooltip: 'Copier le code',
                  onCopy:
                      () => copyText(
                        context,
                        text: quiz.code,
                        successMessage: 'Code copié.',
                      ),
                ),
                _CopyRow(
                  label: 'Lien',
                  value: link,
                  tooltip: 'Copier le lien',
                  onCopy:
                      () => copyText(
                        context,
                        text: link,
                        successMessage: 'Lien copié.',
                      ),
                ),
                const SizedBox(height: 28),
                QodeButton(label: 'Partager le lien', onPressed: onShare),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: onHome,
                  child: const Text('Retour à l’accueil'),
                ),
              ],
            ),
          ),
        ),
        const _QuizBadge(),
      ],
    );
  }
}

class _QuizBadge extends StatelessWidget {
  const _QuizBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 140,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Image.asset(
            'assets/images/quiz_badge.png',
            excludeFromSemantics: true,
          ),
          Positioned(
            top: 88,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              color: Colors.white,
              child: const Text(
                'Quiz Qode',
                style: TextStyle(
                  color: CreateQuizColors.badge,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.label,
    required this.value,
    required this.tooltip,
    required this.onCopy,
  });

  final String label;
  final String value;
  final String tooltip;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: CreateQuizColors.link),
          ),
        ),
        IconButton(
          onPressed: onCopy,
          tooltip: tooltip,
          icon: const Icon(
            Icons.file_copy,
            size: 18,
            color: CreateQuizColors.link,
          ),
        ),
      ],
    );
  }
}
