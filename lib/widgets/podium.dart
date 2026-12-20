import 'package:flutter/material.dart';

import '../models/leaderboard_entry.dart';

class Podium extends StatelessWidget {
  const Podium({super.key, required this.topThree});

  final List<LeaderboardEntry> topThree;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
