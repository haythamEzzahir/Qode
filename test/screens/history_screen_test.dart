import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/providers/history_provider.dart';
import 'package:qode/screens/history_screen.dart';
import 'package:qode/widgets/attempt_tile.dart';

import '../support/dev2_test_data.dart';

/// Other screens are placeholders, so this file only tests its own screen.
Widget _app(HistoryProvider history, Widget start) {
  return ChangeNotifierProvider.value(
    value: history,
    child: MaterialApp(
      theme: AppTheme.light(),
      home: start,
      onGenerateRoute: (settings) {
        final text = switch (settings.name) {
          AppRoutes.correction => 'Correction of ${settings.arguments}',
          AppRoutes.home => 'Home route',
          _ => 'Unknown route',
        };
        return MaterialPageRoute<void>(
          builder: (_) => Scaffold(body: Text(text)),
        );
      },
    ),
  );
}

void main() {
  group('AttemptTile', () {
    testWidgets('shows language, level, date and score, and reacts to taps', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttemptTile(attempt: testAttempt(), onTap: () => taps++),
          ),
        ),
      );

      expect(find.text('Dart – Débutant'), findsOneWidget);
      expect(find.text('21/12/2026 à 09:05'), findsOneWidget);
      expect(find.text('4/5'), findsOneWidget);
      expect(find.text('80 %'), findsOneWidget);

      await tester.tap(find.byType(AttemptTile));
      expect(taps, 1);
    });
  });

  group('HistoryScreen', () {
    testWidgets('empty history shows an empty state', (tester) async {
      await tester.pumpWidget(_app(HistoryProvider(), const HistoryScreen()));

      expect(find.textContaining('Aucune tentative pour le moment.'), findsOne);
      expect(find.byType(AttemptTile), findsNothing);
    });

    testWidgets('lists attempts newest first with the indicators', (
      tester,
    ) async {
      useTallView(tester);
      final history =
          HistoryProvider()
            ..add(testAttempt(id: 'old', date: DateTime(2026, 12, 20)))
            ..add(
              testAttempt(
                id: 'new',
                language: 'Python',
                date: DateTime(2026, 12, 21),
                answers: const [1, 0, 0, 0, 0],
                score: 1,
              ),
            );

      await tester.pumpWidget(_app(history, const HistoryScreen()));

      final titles =
          tester
              .widgetList<AttemptTile>(find.byType(AttemptTile))
              .map((tile) => tile.attempt.id)
              .toList();
      expect(titles, ['new', 'old']);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('50 %'), findsOneWidget);
      expect(find.text('Moyenne'), findsOneWidget);
      expect(find.text('Meilleur'), findsOneWidget);
    });

    testWidgets('filters by language', (tester) async {
      useTallView(tester);
      final history =
          HistoryProvider()
            ..add(testAttempt(id: 'd1'))
            ..add(testAttempt(id: 'p1', language: 'Python'));
      await tester.pumpWidget(_app(history, const HistoryScreen()));
      expect(find.byType(AttemptTile), findsNWidgets(2));

      await tester.tap(find.widgetWithText(ChoiceChip, 'Python'));
      await tester.pumpAndSettle();

      final shown = tester.widget<AttemptTile>(find.byType(AttemptTile));
      expect(find.byType(AttemptTile), findsOneWidget);
      expect(shown.attempt.id, 'p1');

      await tester.tap(find.widgetWithText(ChoiceChip, 'Tous'));
      await tester.pumpAndSettle();
      expect(find.byType(AttemptTile), findsNWidgets(2));
    });

    testWidgets('tapping an attempt opens its correction', (tester) async {
      useTallView(tester);
      final history = HistoryProvider()..add(testAttempt());
      await tester.pumpWidget(_app(history, const HistoryScreen()));

      await tester.tap(find.byType(AttemptTile));
      await tester.pumpAndSettle();

      expect(find.text('Correction of a1'), findsOneWidget);
    });

    testWidgets('refreshes when a new attempt is added', (tester) async {
      useTallView(tester);
      final history = HistoryProvider()..add(testAttempt());
      await tester.pumpWidget(_app(history, const HistoryScreen()));
      expect(find.byType(AttemptTile), findsOneWidget);

      history.add(testAttempt(id: 'a2', date: DateTime(2026, 12, 22)));
      await tester.pumpAndSettle();

      expect(find.byType(AttemptTile), findsNWidgets(2));
    });
  });
}
