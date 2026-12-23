import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// White bar with a notch for the round "+" button, as in Figma.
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
    // The home indicator of recent phones already leaves free space.
    final inset = math.max(0.0, MediaQuery.viewPaddingOf(context).bottom - 12);

    return SizedBox(
      height: _buttonOverlap + _barHeight + inset,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(
            top: _buttonOverlap,
            child: CustomPaint(
              painter: const _NotchedBarPainter(),
              child: Padding(
                padding: EdgeInsets.fromLTRB(8, 8, 8, inset),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _BottomBarItem(
                              icon: const _NavImage('nav_home'),
                              selectedIcon: const _NavImage('nav_home_filled'),
                              label: 'Accueil',
                              selected: currentIndex == 0,
                              onTap: () => onTabSelected(0),
                            ),
                          ),
                          Expanded(
                            child: _BottomBarItem(
                              icon: const _NavImage('nav_quiz'),
                              selectedIcon: const _NavImage('nav_quiz_filled'),
                              label: 'Quiz',
                              selected: currentIndex == 1,
                              onTap: () => onTabSelected(1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: _buttonSize + 8),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _BottomBarItem(
                              icon: const _NavImage('nav_leaderboard'),
                              selectedIcon: const _NavImage('nav_leaderboard'),
                              label: 'Classement',
                              selected: currentIndex == 2,
                              onTap: () => onTabSelected(2),
                            ),
                          ),
                          Expanded(
                            child: _BottomBarItem(
                              icon: const Icon(Icons.person_outline_rounded),
                              selectedIcon: const Icon(Icons.person_rounded),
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
          Tooltip(
            message: 'Créer un quiz',
            child: Material(
              color: AppColors.primaryDark,
              shape: const CircleBorder(),
              elevation: 6,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onCreatePressed,
                child: const SizedBox.square(
                  dimension: _buttonSize,
                  child: Icon(Icons.add, color: Colors.white, size: 26),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shape exported from Figma ("Subtract"), stretched to the screen width.
class _NotchedBarPainter extends CustomPainter {
  const _NotchedBarPainter();

  static Path _shape(Size size) {
    final center = size.width / 2;
    const radius = Radius.circular(20);
    return Path()
      ..moveTo(0, size.height)
      ..lineTo(0, 20)
      ..arcToPoint(const Offset(20, 0), radius: radius)
      ..lineTo(center - 52, 0)
      ..cubicTo(center - 41, 0, center - 32.4, 9.8, center - 25.9, 18.7)
      ..cubicTo(center - 20.1, 26.8, center - 10.7, 32, center, 32)
      ..cubicTo(center + 10.7, 32, center + 20.1, 26.8, center + 25.9, 18.7)
      ..cubicTo(center + 32.4, 9.8, center + 41, 0, center + 52, 0)
      ..lineTo(size.width - 20, 0)
      ..arcToPoint(Offset(size.width, 20), radius: radius)
      ..lineTo(size.width, size.height)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final shape = _shape(size);
    canvas
      ..drawPath(
        shape.shift(const Offset(0, -8)),
        Paint()
          ..color = const Color(0x1A062B2D)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      )
      ..drawPath(shape, Paint()..color = AppColors.surface);
  }

  /// Touches above the shape go to the page behind.
  @override
  bool hitTest(Offset position) => position.dy >= 0;

  @override
  bool shouldRepaint(_NotchedBarPainter oldDelegate) => false;
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Widget icon;
  final Widget selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: InkResponse(
        onTap: onTap,
        radius: 48,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 60,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: IconTheme(
                data: IconThemeData(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  size: 24,
                ),
                child: selected ? selectedIcon : icon,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color:
                    selected
                        ? const Color(0xFF3D3D3D)
                        : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavImage extends StatelessWidget {
  const _NavImage(this.name);

  final String name;

  @override
  Widget build(BuildContext context) =>
      ImageIcon(AssetImage('assets/images/$name.png'));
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
    builder: (sheetContext) {
      return SafeArea(
        // Scrolls on a small or landscape phone.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Créer un quiz',
                style: Theme.of(sheetContext).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Choisissez comment démarrer votre prochain quiz.',
                style: Theme.of(sheetContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              _SheetOption(
                icon: Icons.edit_rounded,
                iconColor: AppColors.primary,
                title: 'Créer un quiz',
                subtitle: 'Ajouter vos propres questions',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onCreateQuiz();
                },
              ),
              const SizedBox(height: 12),
              _SheetOption(
                icon: Icons.auto_awesome_rounded,
                iconColor: AppColors.accent,
                title: 'Quiz IA',
                subtitle: 'Générer un quiz avec l’IA',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onAiQuiz();
                },
              ),
              const SizedBox(height: 12),
              _SheetOption(
                icon: Icons.upload_file_rounded,
                iconColor: AppColors.button,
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
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: iconColor),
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
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
