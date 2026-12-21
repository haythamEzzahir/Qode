import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/screens/question_form_screen.dart';

import 'create_flow_test_app.dart';

const _addScreen = QuestionFormScreen(
  args: QuestionFormArgs(quizId: testQuizId),
);
const _editScreen = QuestionFormScreen(
  args: QuestionFormArgs(quizId: testQuizId, questionId: 'q1'),
);

void main() {
  testWidgets('add mode saves a valid question and closes', (tester) async {
    final catalog = testCatalog();
    await pumpScreen(tester, catalog: catalog, screen: _addScreen);
    expect(find.text('Ajouter une question'), findsOneWidget);

    await fillQuestion(tester);
    await tapText(tester, 'Enregistrer');

    expect(
      catalog.questionsOfQuiz(testQuizId).single.statement,
      'Nouvel énoncé',
    );
    expect(find.text('Départ'), findsOneWidget);
  });

  testWidgets('invalid form shows errors and stays open', (tester) async {
    final catalog = testCatalog();
    await pumpScreen(tester, catalog: catalog, screen: _addScreen);

    await tapText(tester, 'Enregistrer');

    expect(find.text('L’énoncé est obligatoire.'), findsOneWidget);
    expect(
      find.text('Choisissez la bonne réponse (entre 0 et 3).'),
      findsOneWidget,
    );
    expect(catalog.questions, isEmpty);
  });

  testWidgets('edit mode is pre-filled and keeps the AI source', (
    tester,
  ) async {
    final catalog = testCatalog([testQuestion('q1', source: ContentSource.ai)]);
    await pumpScreen(tester, catalog: catalog, screen: _editScreen);

    expect(find.text('Modifier la question'), findsOneWidget);
    expect(find.text('Énoncé q1'), findsOneWidget);
    expect(find.text(ContentSource.ai.notice), findsOneWidget);

    await tester.enterText(labeledField('Question du quiz'), 'Énoncé vérifié');
    await tapText(tester, 'Enregistrer');

    final question = catalog.questionsOfQuiz(testQuizId).single;
    expect(question.id, 'q1');
    expect(question.statement, 'Énoncé vérifié');
    expect(question.source, ContentSource.ai);
  });

  testWidgets('unknown question shows an error state', (tester) async {
    await pumpScreen(tester, catalog: testCatalog(), screen: _editScreen);

    expect(find.text('Question introuvable.'), findsOneWidget);
  });
}
