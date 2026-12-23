import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/level.dart';
import '../models/quiz.dart';
import 'quiz_pill.dart';
import 'quiz_visual.dart';

/// One quiz of a list, as in the Figma "Your Quizzes" frame.
class QuizCard extends StatelessWidget {
  const QuizCard({
    super.key,
    required this.quiz,
    required this.questionCount,
    required this.onTap,
    this.badge,
    this.onResult,
    this.onManage,
    this.color = AppColors.surface,
  });

  final Quiz quiz;
  final int questionCount;
  final VoidCallback onTap;
  final String? badge;

  /// Opens the last result. Without it, the button is hidden.
  final VoidCallback? onResult;

  /// Opens the question management. Without it, the button is hidden.
  final VoidCallback? onManage;

  /// White on the cream background, grey on a white sheet.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = badge;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(7, 7, 4, 7),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEDEDFB), width: 2),
                ),
                child: Row(
                  children: [
                    QuizVisual(language: quiz.language),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            quiz.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF3D3D3D),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            questionCount > 1
                                ? '$questionCount questions'
                                : '$questionCount question',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (onResult != null)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.34,
                        ),
                        child: _CardButton(
                          icon: const ImageIcon(
                            AssetImage('assets/images/nav_leaderboard.png'),
                            size: 22,
                          ),
                          label: 'Résultat',
                          onPressed: onResult,
                        ),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // The buttons go to a second line when there is no room.
              Container(
                constraints: const BoxConstraints(minHeight: 36),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runAlignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${quiz.language} • ${quiz.level.label}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (badgeLabel != null)
                          QuizPill(badgeLabel, color: AppColors.accent),
                        if (onManage != null)
                          _CardButton(
                            icon: const Icon(Icons.tune_rounded, size: 20),
                            label: 'Gérer',
                            onPressed: onManage,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      icon: icon,
      // Large text settings make the label smaller instead of cutting it.
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
    );
  }
}
