import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/models/content_source.dart';

import '../support/dev3_test_app.dart';
import '../support/dev3_test_data.dart';

/// Ouvre l'écran de jeu avec un quiz de [count] questions.
Future<Dev3TestApp> _openPlay(
  WidgetTester tester, {
  int count = 3,
  ContentSource source = ContentSource.manual,
}) async {
  final app = Dev3TestApp();
  app.session.start(
    quizId: 'ABC234',
    quizTitle: 'Quiz de test',
    questions: buildQuestions(count, source: source),
  );
  await app.open(tester, AppRoutes.play);
  return app;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows one question at a time with its options', (tester) async {
    await _openPlay(tester);

    expect(find.text('Quiz de test'), findsOneWidget);
    expect(find.text('Question 1/3'), findsOneWidget);
    expect(find.text('Énoncé 1'), findsOneWidget);
    expect(find.text('Énoncé 2'), findsNothing);
    for (final option in ['A1', 'B1', 'C1', 'D1']) {
      expect(find.text(option), findsOneWidget);
    }
  });

  testWidgets('a new choice replaces the old one', (tester) async {
    final app = await _openPlay(tester);

    await _tap(tester, 'A1');
    await _tap(tester, 'C1');

    expect(app.session.answers.first, 2);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
  });

  testWidgets('previous and next move between the questions', (tester) async {
    await _openPlay(tester);

    await _tap(tester, 'Suivant');
    expect(find.text('Question 2/3'), findsOneWidget);

    await _tap(tester, 'Précédent');
    expect(find.text('Question 1/3'), findsOneWidget);
  });

  testWidgets('previous is disabled on the first question', (tester) async {
    await _openPlay(tester);

    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));

    expect(button.onPressed, isNull);
  });

  testWidgets('unanswered questions block the submission (BR-04)', (
    tester,
  ) async {
    final app = await _openPlay(tester);
    await _tap(tester, 'B1');
    await _tap(tester, 'Suivant');
    await _tap(tester, 'Suivant');

    await _tap(tester, 'Terminer');

    expect(find.text('Questions sans réponse : 2, 3'), findsOneWidget);
    // La première question sans réponse s'ouvre pour aider l'utilisateur.
    expect(find.text('Question 2/3'), findsOneWidget);
    expect(app.history.added, isEmpty);
    expect(app.session.isActive, isTrue);
  });

  testWidgets('submit saves the attempt and opens the result', (tester) async {
    final app = await _openPlay(tester, count: 2);
    await _tap(tester, 'B1');
    await _tap(tester, 'Suivant');
    await _tap(tester, 'A2');

    await _tap(tester, 'Terminer');

    final attempt = app.history.added.single;
    expect(attempt.score, 1);
    expect(find.text('Résultat ${attempt.id}'), findsOneWidget);

    // L'écran de jeu a été remplacé : le retour mène à l'accueil.
    app.navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('Accueil'), findsOneWidget);
  });

  testWidgets('a double tap creates only one attempt (BR-14)', (tester) async {
    final app = await _openPlay(tester, count: 1);
    await _tap(tester, 'B1');

    // Appuie deux fois avant que l'écran ait le temps de changer.
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    button.onPressed!();
    button.onPressed!();
    await tester.pumpAndSettle();

    expect(app.history.added, hasLength(1));
  });

  group('leaving a quiz in progress', () {
    testWidgets('cancel stays on the question', (tester) async {
      final app = await _openPlay(tester);
      await _tap(tester, 'A1');

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Quitter le quiz ?'), findsOneWidget);

      await _tap(tester, 'Annuler');

      expect(find.text('Question 1/3'), findsOneWidget);
      expect(app.session.answers.first, 0);
    });

    testWidgets('confirm clears the session and goes back', (tester) async {
      final app = await _openPlay(tester);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitter'));

      // Pendant l'animation de fermeture, aucun message ne doit apparaître.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Aucun quiz en cours.'), findsNothing);

      await tester.pumpAndSettle();
      expect(find.text('Accueil'), findsOneWidget);
      expect(app.session.isActive, isFalse);
      expect(app.session.questions, isEmpty);
      expect(app.history.added, isEmpty);
    });

    testWidgets('the phone back button also asks', (tester) async {
      final app = await _openPlay(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Quitter le quiz ?'), findsOneWidget);
      expect(app.session.isActive, isTrue);
    });
  });

  testWidgets('shows the notice on AI questions only (BR-08)', (tester) async {
    await _openPlay(tester, source: ContentSource.ai);
    expect(find.text(ContentSource.ai.notice), findsOneWidget);

    await _openPlay(tester);
    expect(find.text(ContentSource.ai.notice), findsNothing);
  });

  testWidgets('shows an empty state without a session', (tester) async {
    await Dev3TestApp().open(tester, AppRoutes.play);

    expect(find.text('Aucun quiz en cours.'), findsOneWidget);
    await _tap(tester, 'Retour');
    expect(find.text('Accueil'), findsOneWidget);
  });
}
