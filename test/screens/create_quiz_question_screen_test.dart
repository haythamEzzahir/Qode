import 'package:flutter_test/flutter_test.dart';
import 'package:qode/screens/create_quiz_question_screen.dart';

import 'create_flow_test_app.dart';

const _screen = CreateQuizQuestionScreen(quizId: testQuizId);

void main() {
  testWidgets('blank question shows field errors and saves nothing', (
    tester,
  ) async {
    final catalog = testCatalog();
    await pumpScreen(tester, catalog: catalog, screen: _screen);
    expect(find.text(testQuizId), findsOneWidget);

    await tapText(tester, 'Question suivante');

    expect(find.text('L’énoncé est obligatoire.'), findsOneWidget);
    expect(find.text('Toutes les options sont obligatoires.'), findsOneWidget);
    expect(find.text('L’explication est obligatoire.'), findsOneWidget);
    expect(catalog.questions, isEmpty);
  });

  testWidgets('duplicate options are rejected (BR-02)', (tester) async {
    final catalog = testCatalog();
    await pumpScreen(tester, catalog: catalog, screen: _screen);

    await fillQuestion(tester, options: const ['A', 'a', 'C', 'D']);
    await tapText(tester, 'Question suivante');

    expect(find.text('Les options doivent être différentes.'), findsOneWidget);
    expect(catalog.questions, isEmpty);
  });

  testWidgets('valid question is saved and an empty one is shown', (
    tester,
  ) async {
    final catalog = testCatalog();
    await pumpScreen(tester, catalog: catalog, screen: _screen);

    await fillQuestion(tester);
    await tapText(tester, 'Question suivante');

    final saved = catalog.questionsOfQuiz(testQuizId).single;
    expect(saved.options, ['A', 'B', 'C', 'D']);
    expect(saved.correctIndex, 1);
    expect(saved.language, 'Dart');
    expect(find.text('Question 2'), findsOneWidget);
    expect(find.text('Nouvel énoncé'), findsNothing);
  });

  testWidgets('previous question can be corrected without adding a new one', (
    tester,
  ) async {
    final catalog = testCatalog([testQuestion('q1')]);
    await pumpScreen(tester, catalog: catalog, screen: _screen);

    await tester.enterText(labeledField('Question du quiz'), 'Brouillon');
    await tapText(tester, 'Précédente');
    expect(find.text('Énoncé q1'), findsOneWidget);

    await tester.enterText(labeledField('Question du quiz'), 'Énoncé corrigé');
    await tapText(tester, 'Question suivante');

    expect(
      catalog.questionsOfQuiz(testQuizId).single.statement,
      'Énoncé corrigé',
    );
    expect(find.text('Brouillon'), findsOneWidget);
  });

  testWidgets('finish is blocked while the quiz has no question', (
    tester,
  ) async {
    await pumpScreen(tester, catalog: testCatalog(), screen: _screen);

    await tapText(tester, 'Terminer');

    expect(find.text('L’énoncé est obligatoire.'), findsOneWidget);
    expect(find.text('Route /share'), findsNothing);
  });

  testWidgets('finish saves the last question and opens share', (tester) async {
    final catalog = testCatalog();
    await pumpScreen(tester, catalog: catalog, screen: _screen);

    await fillQuestion(tester);
    await tapText(tester, 'Terminer');

    expect(catalog.questionsOfQuiz(testQuizId), hasLength(1));
    expect(find.text('Route /share'), findsOneWidget);
  });

  testWidgets('finish ignores an empty extra question', (tester) async {
    final catalog = testCatalog([testQuestion('q1')]);
    await pumpScreen(tester, catalog: catalog, screen: _screen);

    await tapText(tester, 'Terminer');

    expect(catalog.questionsOfQuiz(testQuizId), hasLength(1));
    expect(find.text('Route /share'), findsOneWidget);
  });

  testWidgets('unknown quiz shows a way back home', (tester) async {
    await pumpScreen(
      tester,
      catalog: testCatalog(),
      screen: const CreateQuizQuestionScreen(quizId: 'XXXXXX'),
    );

    expect(find.text('Quiz introuvable.'), findsOneWidget);
    await tapText(tester, 'Retour à l’accueil');
    expect(find.text('Route /home'), findsOneWidget);
  });
}
