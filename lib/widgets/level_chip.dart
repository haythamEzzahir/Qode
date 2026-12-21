import 'package:flutter/material.dart';

import '../models/level.dart';

/// One level choice: Débutant, Intermédiaire or Avancé.
class LevelChip extends StatelessWidget {
  const LevelChip({
    super.key,
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final Level level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(level.label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
