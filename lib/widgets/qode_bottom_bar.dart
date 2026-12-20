import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class QodeBottomBar extends StatelessWidget {
  const QodeBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onCreatePressed,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCreatePressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: _BottomBarItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Accueil',
                selected: currentIndex == 0,
                onTap: () => onTabSelected(0),
              ),
            ),
            Expanded(
              child: _BottomBarItem(
                icon: Icons.quiz_outlined,
                selectedIcon: Icons.quiz,
                label: 'Quiz',
                selected: currentIndex == 1,
                onTap: () => onTabSelected(1),
              ),
            ),
            Expanded(
              child: SizedBox(
                height: 48,
                child: Center(
                  child: IconButton.filled(
                    tooltip: 'Créer un quiz',
                    onPressed: onCreatePressed,
                    icon: const Icon(Icons.add),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _BottomBarItem(
                icon: Icons.leaderboard_outlined,
                selectedIcon: Icons.leaderboard,
                label: 'Classement',
                selected: currentIndex == 2,
                onTap: () => onTabSelected(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? selectedIcon : icon, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showCreateQuizSheet(
  BuildContext context, {
  required VoidCallback onCreateQuiz,
  required VoidCallback onAiQuiz,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Créer un quiz',
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Créer un quiz'),
                  subtitle: const Text('Ajouter vos propres questions'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onCreateQuiz();
                  },
                ),
              ),
              const SizedBox(height: 10),
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: const Text('Quiz IA'),
                  subtitle: const Text('Générer un quiz avec l’IA'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onAiQuiz();
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
