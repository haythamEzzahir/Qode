import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'tech_logo.dart';

/// Squircle icon tile of a quiz: the language logo on a soft tinted square.
class QuizVisual extends StatelessWidget {
  const QuizVisual({super.key, required this.language, this.size = 64});

  final String language;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pink = const {
      'python',
      'java',
      'sql',
      'c++',
    }.contains(language.toLowerCase());

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: pink ? AppColors.softPink : AppColors.softBlue,
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: AppShadows.hairline),
      ),
      child: TechLogo(language: language, size: size * 0.74),
    );
  }
}
