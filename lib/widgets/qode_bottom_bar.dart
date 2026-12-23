import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';

/// Floating translucent iOS-style tab bar with a raised create button.
///
/// The button sticks out above the bar: use `extendBody: true` in the
/// [Scaffold] and end the page with [bottomSpace], so it scrolls behind.
class QodeBottomBar extends StatelessWidget {
  const QodeBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onCreatePressed,
  });

  static const double _barHeight = 76;
  static const double _buttonSize = 68;
  static const double _buttonOverlap = 47;

  /// Space to keep below the last item of the page.
  static double bottomSpace(BuildContext context) =>
      _barHeight + _buttonOverlap + MediaQuery.viewPaddingOf(context).bottom;

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCreatePressed;

  @override
  Widget build(BuildContext context) {
    final inset = math.max(0.0, MediaQuery.viewPaddingOf(context).bottom - 12);

    return SizedBox(
      height: _buttonOverlap + _barHeight + inset,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(
            top: _buttonOverlap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, inset),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: AppShadows.hairline),
                      boxShadow: AppShadows.floating,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _BottomBarItem(
                                    icon: Icons.house_outlined,
                                    selectedIcon: Icons.house_rounded,
                                    label: 'Accueil',
                                    selected: currentIndex == 0,
                                    onTap: () => onTabSelected(0),
                                  ),
                                ),
                                Expanded(
                                  child: _BottomBarItem(
                                    icon: Icons.library_books_outlined,
                                    selectedIcon: Icons.library_books_rounded,
                                    label: 'Quiz',
                                    selected: currentIndex == 1,
                                    onTap: () => onTabSelected(1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: _buttonSize + 10),
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _BottomBarItem(
                                    icon: Icons.emoji_events_outlined,
                                    selectedIcon: Icons.emoji_events_rounded,
                                    label: 'Classement',
                                    selected: currentIndex == 2,
                                    onTap: () => onTabSelected(2),
                                  ),
                                ),
                                Expanded(
                                  child: _BottomBarItem(
                                    icon: Icons.person_outline_rounded,
                                    selectedIcon: Icons.person_rounded,
                                    label: 'Profil',
                                    selected: currentIndex == 3,
                                    onTap: () => onTabSelected(3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Tooltip(
            message: 'Créer un quiz',
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.34),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    onCreatePressed();
                  },
                  customBorder: const CircleBorder(),
                  child: const SizedBox.square(
                    dimension: _buttonSize,
                    child: Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBarItem extends StatefulWidget {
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
  State<_BottomBarItem> createState() => _BottomBarItemState();
}

class _BottomBarItemState extends State<_BottomBarItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      selected: widget.selected,
      child: InkResponse(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        radius: 44,
        onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1,
          duration: AppMotion.duration(context, AppMotion.press),
          curve: AppMotion.easeOut,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: AppMotion.duration(context, AppMotion.fast),
                curve: AppMotion.easeOut,
                width: 56,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      widget.selected
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  widget.selected ? widget.selectedIcon : widget.icon,
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontSize: 10.5,
                  fontWeight:
                      widget.selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showCreateQuizSheet(
  BuildContext context, {
  required VoidCallback onCreateQuiz,
  required VoidCallback onAiQuiz,
  required VoidCallback onCourseQuiz,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    builder: (sheetContext) {
      return SafeArea(
        // Scrolls on a small or landscape phone.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Créer un quiz',
                style: Theme.of(
                  sheetContext,
                ).textTheme.titleLarge?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 4),
              Text(
                'Choisissez comment démarrer votre prochain quiz.',
                style: Theme.of(sheetContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              _SheetOption(
                icon: Icons.edit_outlined,
                iconColor: AppColors.primary,
                title: 'Créer un quiz',
                subtitle: 'Ajouter vos propres questions',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onCreateQuiz();
                },
              ),
              const SizedBox(height: 10),
              _SheetOption(
                icon: Icons.auto_awesome_outlined,
                iconColor: AppColors.primary,
                title: 'Quiz IA',
                subtitle: 'Générer un quiz avec l’IA',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onAiQuiz();
                },
              ),
              const SizedBox(height: 10),
              _SheetOption(
                icon: Icons.document_scanner_outlined,
                iconColor: AppColors.success,
                title: 'Quiz d’un cours',
                subtitle: 'Réviser un cours en PDF',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onCourseQuiz();
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: iconColor, size: 23),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.hint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
