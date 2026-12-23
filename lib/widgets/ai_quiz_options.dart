import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/level.dart';
import '../providers/ai_quiz_provider.dart';
import 'level_chip.dart';

/// Level and number of questions of an AI quiz (BR-13).
class AiQuizOptions extends StatelessWidget {
  const AiQuizOptions({super.key});

  @override
  Widget build(BuildContext context) {
    final ai = context.watch<AiQuizProvider>();
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Niveau', style: titleStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final level in Level.values)
              LevelChip(
                level: level,
                selected: level == ai.level,
                onTap: () => ai.selectLevel(level),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Nombre de questions', style: titleStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final count in AiQuizProvider.countOptions)
              ChoiceChip(
                label: Text('$count'),
                selected: count == ai.count,
                onSelected: (_) => ai.setCount(count),
              ),
          ],
        ),
      ],
    );
  }
}
