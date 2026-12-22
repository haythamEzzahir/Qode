import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/providers/history_provider.dart';
import 'package:qode/screens/result_screen.dart';
import 'package:qode/widgets/score_summary.dart';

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
          AppRoutes.history => 'History route',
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
  group('ScoreSummary', () {
    testWidgets('shows 4/5 and a rounded 80 %', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ScoreSummary(score: 4, total: 5, percent: 80)),
        ),
      );

      expect(find.text('4/5'), findsOneWidget);
      expect(find.text('80 %'), findsOneWidget);
    });

    testWidgets('rounds the percent to the nearest integer', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ScoreSummary(score: 2, total: 3, percent: 200 / 3),
          ),
        ),
      );

      expect(find.text('67 %'), findsOneWidget);
    });
  });

  group('ResultScreen', () {
    testWidgets('shows score, percent, message and the notice', (tester) async {
      useTallView(tester);
      final history = HistoryProvider()..add(testAttempt());

      await tester.pumpWidget(
        _app(history, const ResultScreen(attemptId: 'a1')),
      );

      expect(find.text('4/5'), findsOneWidget);
      expect(find.text('80 %'), findsOneWidget);
      expect(find.text('Excellent travail !'), findsOneWidget);
      expect(find.text('Le score n’est pas une certification'), findsOneWidget);
      expect(find.text('Dart – Débutant'), findsOneWidget);
    });

    testWidgets('Voir la correction opens the correction of this attempt', (
      tester,
    ) async {
      useTallView(tester);
      final history = HistoryProvider()..add(testAttempt());
      await tester.pumpWidget(
        _app(history, const ResultScreen(attemptId: 'a1')),
      );

      await tester.tap(find.text('Voir la correction'));
      await tester.pumpAndSettle();

      expect(find.text('Correction of a1'), findsOneWidget);
    });

    testWidgets('Historique and Accueil navigate', (tester) async {
      useTallView(tester);
      final history = HistoryProvider()..add(testAttempt());
      await tester.pumpWidget(
        _app(history, const ResultScreen(attemptId: 'a1')),
      );

      await tester.tap(find.text('Historique'));
      await tester.pumpAndSettle();
      expect(find.text('History route'), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accueil'));
      await tester.pumpAndSettle();

      expect(find.text('Home route'), findsOneWidget);
      expect(
        tester.state<NavigatorState>(find.byType(Navigator)).canPop(),
        isFalse,
      );
    });

    testWidgets('an unknown attempt shows an error with a way home', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(HistoryProvider(), const ResultScreen(attemptId: 'missing')),
      );

      expect(find.text('Ce résultat est introuvable.'), findsOneWidget);

      await tester.tap(find.text('Retour à l’accueil'));
      await tester.pumpAndSettle();
      expect(find.text('Home route'), findsOneWidget);
    });
  });
}
