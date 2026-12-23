import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/leaderboard_entry.dart';
import 'initials_avatar.dart';

/// One player of the full ranking.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({super.key, required this.rank, required this.entry});

  static const _avatarColors = [
    Color(0xFFD9C4FA),
    AppColors.softPink,
    Color(0xFFBFEFE6),
    AppColors.softBlue,
  ];

  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final quizLabel =
        entry.quizzesPlayed > 1
            ? '${entry.quizzesPlayed} quiz joués'
            : '${entry.quizzesPlayed} quiz joué';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            child: Text('$rank', style: const TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 12),
          InitialsAvatar(
            name: entry.name,
            background: _avatarColors[rank % _avatarColors.length],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(quizLabel, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.points} pts',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
