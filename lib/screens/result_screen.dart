import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/level.dart';
import '../providers/history_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/qode_button.dart';
import '../widgets/quiz_pill.dart';
import '../widgets/score_summary.dart';
import '../widgets/stacked_sheet.dart';
import '../widgets/tech_logo.dart';

/// N4. Score of a saved attempt, read from its snapshot (BR-03, BR-05, BR-08).
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.attemptId});

  final String attemptId;

  static const String notice = 'Le score n’est pas une certification';

  @override
  Widget build(BuildContext context) {
    final attempt = context.watch<HistoryProvider>().findById(attemptId);
    if (attempt == null) {
      return Scaffold(
        appBar: QodeAppBar(title: const Text('Résultat')),
        body: EmptyState(
          message: 'Ce résultat est introuvable.',
          icon: Icons.error_outline,
          actionLabel: 'Retour à l’accueil',
          onAction: () => _goHome(context),
        ),
      );
    }

    final level = attempt.level;
    final subtitle =
        level == null
            ? attempt.language
            : '${attempt.language} – ${level.label}';
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: QodeAppBar(title: const Text('Résultat')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          StackedSheet(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: Column(
              children: [
                if (subtitle.isNotEmpty) ...[
                  TechLogo(language: attempt.language, size: 64),
                  const SizedBox(height: 8),
                  QuizPill(subtitle, color: AppColors.primary),
                ],
                const SizedBox(height: 24),
                ScoreSummary(
                  score: attempt.score,
                  total: attempt.total,
                  percent: attempt.percent,
                ),
                const SizedBox(height: 20),
                Text(
                  _message(attempt.percent),
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.softBlue,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppShadows.hairline),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notice,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'C’est une aide à la révision.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          QodeButton(
            label: 'Voir la correction',
            icon: Icons.fact_check_outlined,
            onPressed:
                () => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.correction, arguments: attempt.id),
          ),
          const SizedBox(height: 12),
          QodeButton(
            label: 'Historique',
            icon: Icons.history,
            outlined: true,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.history),
          ),
          const SizedBox(height: 12),
          QodeButton(
            label: 'Accueil',
            icon: Icons.home_outlined,
            outlined: true,
            onPressed: () => _goHome(context),
          ),
        ],
      ),
    );
  }

  static String _message(double percent) {
    if (percent >= 80) {
      return 'Excellent travail !';
    }
    if (percent >= 50) {
      return 'Bien joué, continuez !';
    }
    return 'Continuez à réviser !';
  }

  static void _goHome(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
  }
}
