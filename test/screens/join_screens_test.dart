import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_routes.dart';

import '../support/dev3_test_app.dart';
import '../support/dev3_test_data.dart';

/// Application avec un seul quiz : code ABC234, 3 questions.
Dev3TestApp _appWithQuiz() {
  final questions = buildQuestions(3);
  return Dev3TestApp(
    questions: questions,
    quizzes: [buildQuiz(questions: questions)],
  );
}

Future<void> _submitCode(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextField), code);
  await tester.tap(find.text('Rechercher'));
  await tester.pumpAndSettle();
}

void main() {
  group('EnterCodeScreen', () {
    testWidgets('shows an error for an empty code', (tester) async {
      await _appWithQuiz().open(tester, AppRoutes.join);

      await _submitCode(tester, '   ');

      expect(find.text('Saisissez le code du quiz.'), findsOneWidget);
    });

    testWidgets('shows an error for a badly formed code', (tester) async {
      await _appWithQuiz().open(tester, AppRoutes.join);

      for (final code in ['ABC', 'ABC2345', 'ABC-34']) {
        await _submitCode(tester, code);
        expect(
          find.text('Le code contient 6 lettres ou chiffres.'),
          findsOneWidget,
          reason: code,
        );
      }
    });

    testWidgets('accepts spaces and lowercase letters (BR-10)', (tester) async {
      await _appWithQuiz().open(tester, AppRoutes.join);

      await _submitCode(tester, '  abc234 ');

      expect(find.text('Quiz de test'), findsOneWidget);
    });
  });

  group('QuizFoundScreen', () {
    testWidgets('shows the quiz details', (tester) async {
      await _appWithQuiz().open(
        tester,
        AppRoutes.quizFound,
        arguments: 'ABC234',
      );

      expect(find.text('Quiz de test'), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);
      expect(find.text('Débutant'), findsOneWidget);
      expect(find.text('3 questions'), findsOneWidget);
    });

    testWidgets('starts the session and opens play', (tester) async {
      final app = _appWithQuiz();
      await app.open(tester, AppRoutes.quizFound, arguments: 'ABC234');

      await tester.tap(find.text('Commencer'));
      await tester.pumpAndSettle();

      expect(app.session.isActive, isTrue);
      expect(app.session.quizId, 'ABC234');
      expect(find.text('Question 1/3'), findsOneWidget);
    });

    testWidgets('shows an empty state for an unknown code', (tester) async {
      await _appWithQuiz().open(tester, AppRoutes.join);
      await _submitCode(tester, 'ZZZZZZ');

      expect(find.text('Quiz introuvable'), findsOneWidget);
      expect(find.textContaining('ZZZZZZ'), findsOneWidget);
      expect(find.text('Commencer'), findsNothing);

      // Le bouton ramène au formulaire du code.
      await tester.tap(find.text('Essayer un autre code'));
      await tester.pumpAndSettle();
      expect(find.text('Rechercher'), findsOneWidget);
    });

    testWidgets('does not start a quiz without questions (BR-14)', (
      tester,
    ) async {
      final app = Dev3TestApp(quizzes: [buildQuiz()]);
      await app.open(tester, AppRoutes.quizFound, arguments: 'ABC234');

      await tester.tap(find.text('Commencer'));
      await tester.pumpAndSettle();

      expect(find.text('Ce quiz ne contient aucune question.'), findsOneWidget);
      expect(app.session.isActive, isFalse);
    });
  });
}
