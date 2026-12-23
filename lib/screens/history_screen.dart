import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../providers/history_provider.dart';
import '../widgets/attempt_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_app_bar.dart';

/// N6. Every finished attempt, newest first, with a language filter and
/// indicators (BR-07, BR-15).
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String? _language;

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();

    if (history.count == 0) {
      return Scaffold(
        appBar: QodeAppBar(title: const Text('Historique')),
        body: EmptyState(
          message:
              'Aucune tentative pour le moment.\n'
              'Jouez un quiz pour retrouver vos résultats ici.',
          icon: Icons.history,
          actionLabel: 'Jouer un quiz',
          onAction:
              () => Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
        ),
      );
    }

    final languages = history.languages;
    final selected = languages.contains(_language) ? _language : null;
    final attempts = history.filter(language: selected);

    return Scaffold(
      appBar: QodeAppBar(title: const Text('Historique')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(
              children: [
                _Indicator(label: 'Tentatives', value: '${history.count}'),
                const SizedBox(width: 10),
                _Indicator(
                  label: 'Moyenne',
                  value: '${history.averagePercent!.round()} %',
                ),
                const SizedBox(width: 10),
                _Indicator(
                  label: 'Meilleur',
                  value: '${history.bestPercent!.round()} %',
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _LanguageChip(
                  label: 'Tous',
                  selected: selected == null,
                  onSelected: () => setState(() => _language = null),
                ),
                for (final language in languages)
                  _LanguageChip(
                    label: language,
                    selected: selected == language,
                    onSelected: () => setState(() => _language = language),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child:
                attempts.isEmpty
                    ? EmptyState(
                      message: 'Aucune tentative pour ce langage.',
                      icon: Icons.filter_alt_off_outlined,
                      actionLabel: 'Effacer le filtre',
                      onAction: () => setState(() => _language = null),
                    )
                    : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: attempts.length,
                      itemBuilder: (context, index) {
                        final attempt = attempts[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AttemptTile(
                            attempt: attempt,
                            onTap:
                                () => Navigator.of(context).pushNamed(
                                  AppRoutes.correction,
                                  arguments: attempt.id,
                                ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Text(
                value,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(label, style: textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
