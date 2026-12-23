import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/leaderboard_entry.dart';
import 'initials_avatar.dart';

/// One player of the full ranking.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({super.key, required this.rank, required this.entry});

  static const _avatarColors = [
    Color(0xFFE8DEFB),
    AppColors.softPink,
    Color(0xFFD8F3EB),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppShadows.hairline),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: rank <= 3 ? AppColors.primary : AppColors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 10),
          InitialsAvatar(
            name: entry.name,
            background: _avatarColors[rank % _avatarColors.length],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(quizLabel, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.points} pts',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
