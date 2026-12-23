import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Small rounded label: language, level or source of a quiz.
class QuizPill extends StatelessWidget {
  const QuizPill(
    this.text, {
    super.key,
    this.color = AppColors.textPrimary,
    this.background = AppColors.pill,
  });

  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}
