import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'quiz_visual.dart';

/// Cards of the technologies on the home page: two per row on a phone, four
/// on a wide screen.
class TechnologyGrid extends StatelessWidget {
  const TechnologyGrid({
    super.key,
    required this.technologies,
    required this.quizCountOf,
    required this.onSelected,
  });

  final List<String> technologies;
  final int Function(String technology) quizCountOf;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.sizeOf(context).width >= 600 ? 4 : 2;
    return Column(
      children: [
        for (var start = 0; start < technologies.length; start += columns)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                for (var i = start; i < start + columns; i++) ...[
                  if (i > start) const SizedBox(width: 12),
                  Expanded(
                    child:
                        i < technologies.length
                            ? _TechnologyCard(
                              technology: technologies[i],
                              quizCount: quizCountOf(technologies[i]),
                              onTap: () => onSelected(technologies[i]),
                            )
                            : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _TechnologyCard extends StatelessWidget {
  const _TechnologyCard({
    required this.technology,
    required this.quizCount,
    required this.onTap,
  });

  final String technology;
  final int quizCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              QuizVisual(language: technology, size: 60),
              const SizedBox(height: 12),
              // A long name gets smaller instead of being cut.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  technology,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$quizCount quiz',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
