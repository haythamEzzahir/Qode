import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/data/technologies.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/services/ai_quiz_service.dart';
import 'package:qode/widgets/qode_button.dart';

import '../support/dev3_test_app.dart';
import '../support/dev3_test_data.dart';

final _aiQuestions = buildQuestions(5, source: ContentSource.ai);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Bouton « Générer mon quiz » de la page.
QodeButton _generateButton(WidgetTester tester) {
  return tester.widget<QodeButton>(
    find.widgetWithText(QodeButton, 'Générer mon quiz'),
  );
}

void main() {
  group('AiQuizScreen', () {
    testWidgets('a language and a level are enough', (tester) async {
      final app = Dev3TestApp();
      await app.open(tester, AppRoutes.aiQuiz);
      for (final technology in technologies) {
        expect(find.text(technology), findsOneWidget, reason: technology);
      }

      await _tap(tester, 'Python');
      expect(app.ai.language, 'Python');
      expect(_generateButton(tester).onPressed, isNull);
      expect(find.text('Choisissez un niveau.'), findsOneWidget);

      await _tap(tester, 'Intermédiaire');
      expect(app.ai.level, Level.intermediate);
      expect(_generateButton(tester).onPressed, isNotNull);

      // Un second appui retire le langage.
      await _tap(tester, 'Python');
      expect(app.ai.language, isNull);
      expect(_generateButton(tester).onPressed, isNull);
    });

    testWidgets('sends what the user wrote', (tester) async {
      final service = FakeAiQuizService(() async => _aiQuestions)
        ..title = 'Les hooks de React';
      final app = Dev3TestApp(aiService: service);
      await app.open(tester, AppRoutes.aiQuiz);

      await tester.enterText(find.byType(TextField), 'Les hooks de React');
      await _tap(tester, 'Avancé');
      await _tap(tester, 'Générer mon quiz');

      expect(service.prompts, ['Les hooks de React']);
      expect(service.requests.single.language, isNull);
      expect(app.catalog.aiQuizzes.single.title, 'Les hooks de React');
      expect(find.text('Question 1/5'), findsOneWidget);
    });

    testWidgets('an idea fills the text box', (tester) async {
      final app = Dev3TestApp();
      await app.open(tester, AppRoutes.aiQuiz, arguments: 'Dart');
      expect(app.ai.language, 'Dart');

      await _tap(tester, 'Jointures SQL');

      expect(app.ai.prompt, contains('jointures SQL'));
      expect(find.text(app.ai.prompt), findsOneWidget);
      expect(app.ai.language, isNull);
    });

    testWidgets('an error keeps what the user wrote', (tester) async {
      final app = Dev3TestApp(
        aiService: FakeAiQuizService(
          () async => throw const AiQuizException('Sujet refusé.'),
        ),
      );
      await app.open(tester, AppRoutes.aiQuiz);
      await tester.enterText(find.byType(TextField), 'Le football');
      await _tap(tester, 'Débutant');
      await _tap(tester, 'Générer mon quiz');
      expect(find.text('Sujet refusé.'), findsOneWidget);

      await _tap(tester, 'Retour');
      expect(find.text('Le football'), findsOneWidget);
      expect(_generateButton(tester).onPressed, isNotNull);
    });

    testWidgets('changes the number of questions', (tester) async {
      final app = Dev3TestApp();
      await app.open(tester, AppRoutes.aiQuiz, arguments: 'Dart');

      await _tap(tester, '15');

      expect(app.ai.count, 15);
    });

    testWidgets('shows an empty state without saved AI quizzes (BR-07)', (
      tester,
    ) async {
      final manual = buildQuiz(title: 'Quiz manuel');
      final app = Dev3TestApp(quizzes: [manual]);
      await app.open(tester, AppRoutes.aiQuiz, arguments: 'Dart');

      expect(find.text('Aucun quiz IA enregistré.'), findsOneWidget);
      expect(find.text('Quiz manuel'), findsNothing);
    });

    testWidgets('plays a saved AI quiz', (tester) async {
      final app = Dev3TestApp(
        questions: _aiQuestions,
        quizzes: [
          buildQuiz(
            title: 'Quiz IA enregistré',
            questions: _aiQuestions,
            source: ContentSource.ai,
          ),
        ],
      );
      await app.open(tester, AppRoutes.aiQuiz, arguments: 'Dart');
      expect(find.text('Aucun quiz IA enregistré.'), findsNothing);

      await _tap(tester, 'Quiz IA enregistré');

      expect(app.session.quizId, 'ABC234');
      expect(find.text('Question 1/5'), findsOneWidget);
    });

    testWidgets('does not start a saved quiz without questions (BR-14)', (
      tester,
    ) async {
      final app = Dev3TestApp(
        quizzes: [buildQuiz(title: 'Quiz vide', source: ContentSource.ai)],
      );
      await app.open(tester, AppRoutes.aiQuiz, arguments: 'Dart');

      await _tap(tester, 'Quiz vide');

      expect(find.text('Ce quiz ne contient aucune question.'), findsOneWidget);
      expect(app.session.isActive, isFalse);
    });

    testWidgets('a double tap sends one request and opens one page', (
      tester,
    ) async {
      final service = FakeAiQuizService(
        () => Completer<List<Question>>().future,
      );
      final app = Dev3TestApp(aiService: service);
      await app.open(tester, AppRoutes.aiQuiz, arguments: 'Dart');
      await _tap(tester, 'Débutant');

      final button = _generateButton(tester);
      button.onPressed!();
      button.onPressed!();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(service.requests, hasLength(1));

      // Un seul retour suffit pour revenir au formulaire.
      // L'animation de chargement ne finit jamais : _tap est inutilisable ici.
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text('Générer mon quiz'), findsOneWidget);
    });
  });
}
