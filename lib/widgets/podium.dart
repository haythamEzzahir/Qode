import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/leaderboard_entry.dart';
import 'initials_avatar.dart';

/// Three soft medal columns with the best players, the first one in the middle.
class Podium extends StatelessWidget {
  const Podium({super.key, required this.topThree});

  final List<LeaderboardEntry> topThree;

  @override
  Widget build(BuildContext context) {
    final entries = topThree.take(3).toList(growable: false);
    if (entries.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (entries.length > 1)
          Flexible(child: _PodiumPlace(entry: entries[1], place: 2)),
        Flexible(child: _PodiumPlace(entry: entries[0], place: 1)),
        if (entries.length > 2)
          Flexible(child: _PodiumPlace(entry: entries[2], place: 3)),
      ],
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  const _PodiumPlace({required this.entry, required this.place});

  static const double _avatarSize = 54;

  final LeaderboardEntry entry;
  final int place;

  @override
  Widget build(BuildContext context) {
    final (label, column, crown, avatar, height) = switch (place) {
      1 => (
        '1er',
        const Color(0xFFE8B94B),
        const Color(0xFFD89A2B),
        const Color(0xFFFFE7B3),
        196.0,
      ),
      2 => (
        '2e',
        const Color(0xFFA8B3C5),
        const Color(0xFF8C99AE),
        const Color(0xFFE6EAF2),
        164.0,
      ),
      _ => (
        '3e',
        const Color(0xFFD69A76),
        const Color(0xFFBD7B55),
        const Color(0xFFFBE2D2),
        128.0,
      ),
    };

    return Container(
      constraints: const BoxConstraints(maxWidth: 160),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium_rounded, color: crown, size: 32),
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: _avatarSize / 2),
                constraints: BoxConstraints(minHeight: height),
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  6,
                  _avatarSize / 2 + 6,
                  6,
                  14,
                ),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.md),
                  ),
                  // Fades out behind the ranking sheet.
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.7, 1],
                    colors: [column, column, column.withValues(alpha: 0.35)],
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${entry.points} pts',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              InitialsAvatar(
                name: entry.name,
                size: _avatarSize,
                background: avatar,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
