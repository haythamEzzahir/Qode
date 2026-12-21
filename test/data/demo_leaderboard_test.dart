import 'package:flutter_test/flutter_test.dart';
import 'package:qode/data/demo_leaderboard.dart';
import 'package:qode/models/leaderboard_entry.dart';

void _expectValidPeriod(List<LeaderboardEntry> entries) {
  expect(entries.length, greaterThanOrEqualTo(8));
  expect(entries.map((entry) => entry.id).toSet(), hasLength(entries.length));
  for (var index = 0; index < entries.length; index++) {
    final entry = entries[index];
    expect(entry.name.trim(), isNotEmpty);
    expect(entry.points, greaterThan(0));
    expect(entry.quizzesPlayed, greaterThan(0));
    if (index > 0) {
      expect(entry.points, lessThanOrEqualTo(entries[index - 1].points));
    }
  }
}

void main() {
  test('weekly leaderboard has sorted, unique demo entries', () {
    _expectValidPeriod(weeklyLeaderboard);
  });

  test('all-time leaderboard has sorted, unique demo entries', () {
    _expectValidPeriod(allTimeLeaderboard);
  });

  test('periods use different top entries', () {
    expect(weeklyLeaderboard.first.name, isNot(allTimeLeaderboard.first.name));
  });
}
