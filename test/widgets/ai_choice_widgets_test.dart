import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/models/level.dart';
import 'package:qode/widgets/level_chip.dart';

/// Affiche un seul widget sur une page.
Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child)),
  );
}

void main() {
  testWidgets('LevelChip shows the French label and reports the tap', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      LevelChip(level: Level.beginner, selected: true, onTap: () => taps++),
    );

    final chip = tester.widget<ChoiceChip>(find.byType(ChoiceChip));
    expect(chip.selected, isTrue);

    await tester.tap(find.text('Débutant'));
    expect(taps, 1);
  });

  for (final selected in [true, false]) {
    testWidgets('LevelChip text is readable, selected: $selected', (
      tester,
    ) async {
      await _pump(
        tester,
        LevelChip(level: Level.beginner, selected: selected, onTap: () {}),
      );

      final text = tester.renderObject<RenderParagraph>(find.text('Débutant'));
      expect(
        text.text.style?.color,
        selected ? Colors.white : AppColors.textPrimary,
      );
    });
  }
}
