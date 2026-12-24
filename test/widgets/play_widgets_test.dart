import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/widgets/option_tile.dart';
import 'package:qode/widgets/quiz_progress_bar.dart';

/// Affiche un seul widget sur une page.
Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child)),
  );
}

void main() {
  group('OptionTile', () {
    testWidgets('shows the text and reports the tap', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        OptionTile(text: 'Réponse A', selected: false, onTap: () => taps++),
      );

      await tester.tap(find.text('Réponse A'));

      expect(taps, 1);
      expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
    });

    testWidgets('shows when it is selected', (tester) async {
      await _pump(
        tester,
        OptionTile(text: 'Réponse A', selected: true, onTap: () {}),
      );

      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    });
  });

  group('QuizProgressBar', () {
    testWidgets('shows the question number and the bar', (tester) async {
      await _pump(tester, const QuizProgressBar(current: 2, total: 5));

      expect(find.text('Question 2/5'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 0.4);
    });

    testWidgets('does not divide by zero', (tester) async {
      await _pump(tester, const QuizProgressBar(current: 0, total: 0));

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 0);
    });
  });
}
