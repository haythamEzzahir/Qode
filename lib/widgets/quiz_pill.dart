import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Small rounded label: language, level or source of a quiz.
class QuizPill extends StatelessWidget {
  const QuizPill(
    this.text, {
    super.key,
    this.color = const Color(0xFF3D3D3D),
    this.background = AppColors.pill,
  });

  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
