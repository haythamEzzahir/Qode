enum LeaderboardPeriod { weekly, allTime }

extension LeaderboardPeriodLabel on LeaderboardPeriod {
  String get label {
    switch (this) {
      case LeaderboardPeriod.weekly:
        return 'Semaine';
      case LeaderboardPeriod.allTime:
        return 'Tout temps';
    }
  }
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.id,
    required this.name,
    required this.points,
    required this.quizzesPlayed,
  });

  final String id;
  final String name;
  final int points;
  final int quizzesPlayed;
}
