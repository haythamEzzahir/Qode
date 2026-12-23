import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'tech_logo.dart';

/// Accent colour of each technology: it tints the card, its border and arrow.
const Map<String, Color> _accents = {
  'Dart': Color(0xFF0B8FB3),
  'Python': Color(0xFF3A6EA5),
  'Java': Color(0xFFD9622B),
  'JavaScript': Color(0xFFD9A400),
  'C': Color(0xFF607D8B),
  'C++': Color(0xFF2F6FDE),
  'PHP': Color(0xFF7E57C2),
  'SQL': Color(0xFF2E9E6B),
};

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
    final accent = _accents[technology] ?? AppColors.primary;
    Color tint(double amount) => Color.lerp(Colors.white, accent, amount)!;

    return Material(
      color: tint(0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: tint(0.30)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TechLogo(language: technology, size: 52),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: tint(0.24),
                      shape: BoxShape.circle,
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // A long name gets smaller instead of being cut. The fixed
              // height keeps the cards of a row aligned.
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(24),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    technology,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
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
