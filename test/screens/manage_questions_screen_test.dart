import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/screens/manage_questions_screen.dart';

import 'create_flow_test_app.dart';

const _screen = ManageQuestionsScreen(quizId: testQuizId);

void main() {
  testWidgets('empty quiz shows an empty state that opens the form (BR-07)', (
    tester,
  ) async {
    await pumpScreen(tester, catalog: testCatalog(), screen: _screen);

    expect(find.text('Ce quiz ne contient aucune question.'), findsOneWidget);
    await tapText(tester, 'Ajouter une question');
    expect(find.text('Route /questions/form'), findsOneWidget);
  });

  testWidgets('lists the questions with the AI notice', (tester) async {
    final catalog = testCatalog([
      testQuestion('q1'),
      testQuestion('q2', source: ContentSource.ai),
    ]);
    await pumpScreen(tester, catalog: catalog, screen: _screen);

    expect(find.text('2 questions'), findsOneWidget);
    expect(find.text('Énoncé q1'), findsOneWidget);
    expect(find.text('Énoncé q2'), findsOneWidget);
    expect(find.text(ContentSource.ai.notice), findsOneWidget);
  });

  testWidgets('delete asks for confirmation and refreshes the list (BR-16)', (
    tester,
  ) async {
    final catalog = testCatalog([testQuestion('q1'), testQuestion('q2')]);
    await pumpScreen(tester, catalog: catalog, screen: _screen);

    await tester.tap(find.byTooltip('Supprimer').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Annuler');
    expect(catalog.questionsOfQuiz(testQuizId), hasLength(2));

    await tester.tap(find.byTooltip('Supprimer').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Supprimer');

    expect(catalog.questionsOfQuiz(testQuizId).single.id, 'q2');
    expect(find.text('Énoncé q1'), findsNothing);
    expect(find.text('1 question'), findsOneWidget);
  });

  testWidgets('edit opens the question form', (tester) async {
    final catalog = testCatalog([testQuestion('q1')]);
    await pumpScreen(tester, catalog: catalog, screen: _screen);

    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();

    expect(find.text('Route /questions/form'), findsOneWidget);
  });
}
