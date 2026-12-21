import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/leaderboard_entry.dart';

class Podium extends StatelessWidget {
  const Podium({super.key, required this.topThree});

  final List<LeaderboardEntry> topThree;

  @override
  Widget build(BuildContext context) {
    final entries = topThree.take(3).toList(growable: false);
    if (entries.isEmpty) return const SizedBox.shrink();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (entries.length > 1)
          Expanded(
            child: _PodiumPlace(entry: entries[1], place: 2, height: 132),
          ),
        if (entries.isNotEmpty)
          Expanded(
            flex: 2,
            child: _PodiumPlace(entry: entries[0], place: 1, height: 150),
          ),
        if (entries.length > 2)
          Expanded(
            child: _PodiumPlace(entry: entries[2], place: 3, height: 116),
          ),
      ],
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  const _PodiumPlace({
    required this.entry,
    required this.place,
    required this.height,
  });

  final LeaderboardEntry entry;
  final int place;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (place) {
      1 => AppColors.accent,
      2 => AppColors.primary,
      _ => AppColors.textSecondary,
    };
    final label = switch (place) {
      1 => '1er',
      2 => '2e',
      _ => '3e',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Card(
        child: Container(
          constraints: BoxConstraints(minHeight: height),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(Icons.emoji_events, color: color, size: 20),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(color: color),
              ),
              const SizedBox(height: 2),
              Text(
                entry.name,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${entry.points} pts',
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
