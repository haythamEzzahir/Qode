import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/widgets/question_tile.dart';

Question _question({
  String statement = 'Que fait final en Dart ?',
  ContentSource source = ContentSource.manual,
}) {
  return Question(
    id: 'q1',
    statement: statement,
    options: const ['A', 'B', 'C', 'D'],
    correctIndex: 0,
    explanation: 'Une variable final est affectée une seule fois.',
    language: 'Dart',
    level: Level.beginner,
    source: source,
  );
}

Future<void> _pumpTile(
  WidgetTester tester, {
  required Question question,
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: ListView(
          children: [
            QuestionTile(
              question: question,
              onEdit: onEdit ?? () {},
              onDelete: onDelete ?? () {},
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  group('QuestionTile', () {
    testWidgets('shows statement, language and level', (tester) async {
      await _pumpTile(tester, question: _question());

      expect(find.text('Que fait final en Dart ?'), findsOneWidget);
      expect(find.text('Dart • Débutant'), findsOneWidget);
    });

    testWidgets('shows the AI notice only for AI questions (BR-08)', (
      tester,
    ) async {
      await _pumpTile(tester, question: _question());
      expect(find.text(ContentSource.ai.notice), findsNothing);

      await _pumpTile(tester, question: _question(source: ContentSource.ai));
      expect(find.text(ContentSource.ai.notice), findsOneWidget);
    });

    testWidgets('edit and delete buttons call their own callback', (
      tester,
    ) async {
      var edits = 0;
      var deletes = 0;
      await _pumpTile(
        tester,
        question: _question(),
        onEdit: () => edits++,
        onDelete: () => deletes++,
      );

      await tester.tap(find.byTooltip('Modifier'));
      expect((edits, deletes), (1, 0));

      await tester.tap(find.byTooltip('Supprimer'));
      expect((edits, deletes), (1, 1));
    });

    testWidgets('long statement fits a narrow phone', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpTile(tester, question: _question(statement: 'mot ' * 75));

      expect(tester.takeException(), isNull);
    });
  });
}
