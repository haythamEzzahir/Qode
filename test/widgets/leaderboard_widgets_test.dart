import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/models/leaderboard_entry.dart';
import 'package:qode/widgets/leaderboard_row.dart';
import 'package:qode/widgets/podium.dart';

LeaderboardEntry _entry(String name, int points) {
  return LeaderboardEntry(
    id: name,
    name: name,
    points: points,
    quizzesPlayed: 4,
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child));
}

Widget _wrapScaled(Widget content) {
  return MaterialApp(
    theme: AppTheme.light(),
    builder: (context, child) {
      return MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(2.0)),
        child: child!,
      );
    },
    home: Scaffold(body: content),
  );
}

void main() {
  testWidgets('LeaderboardRow shows rank, name, points and quiz count', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        LeaderboardRow(
          rank: 3,
          entry: LeaderboardEntry(
            id: 'e',
            name: 'Alice',
            points: 120,
            quizzesPlayed: 2,
          ),
        ),
      ),
    );

    expect(find.text('3'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('120 pts'), findsOneWidget);
    expect(find.text('2 quiz joués'), findsOneWidget);
  });

  testWidgets('Podium renders three places', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Podium(
          topThree: <LeaderboardEntry>[
            _entry('Alice', 300),
            _entry('Bob', 200),
            _entry('Chloé', 100),
          ],
        ),
      ),
    );

    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Chloé'), findsOneWidget);
    expect(find.text('1er'), findsOneWidget);
    expect(find.text('2e'), findsOneWidget);
    expect(find.text('3e'), findsOneWidget);
  });

  testWidgets('Podium with one entry shows only the first place', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(Podium(topThree: <LeaderboardEntry>[_entry('Alice', 300)])),
    );

    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('1er'), findsOneWidget);
    expect(find.text('2e'), findsNothing);
    expect(find.text('3e'), findsNothing);
  });

  testWidgets('Podium does not overflow with large text', (tester) async {
    await tester.pumpWidget(
      _wrapScaled(
        Podium(
          topThree: <LeaderboardEntry>[
            _entry('Alice', 300),
            _entry('Bob', 200),
            _entry('Chloé', 100),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('Podium with no entries is safe', (tester) async {
    await tester.pumpWidget(
      _wrap(Podium(topThree: const <LeaderboardEntry>[])),
    );

    expect(find.byType(Card), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
