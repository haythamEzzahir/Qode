import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/services/ai_quiz_service.dart';

import '../support/dev3_test_app.dart';
import '../support/dev3_test_data.dart';

final _aiQuestions = buildQuestions(5, source: ContentSource.ai);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Ouvre l'écran de génération pendant une demande en cours.
Future<Dev3TestApp> _openGenerating(
  WidgetTester tester,
  FakeAiQuizService service,
) async {
  final app = Dev3TestApp(aiService: service);
  app.ai.selectLanguage('Dart');
  app.ai.selectLevel(Level.beginner);
  unawaited(app.ai.generate());
  await app.open(tester, AppRoutes.aiGenerating, settle: false);
  return app;
}

void main() {
  group('AiGeneratingScreen', () {
    testWidgets('shows the loading state', (tester) async {
      await _openGenerating(
        tester,
        FakeAiQuizService(() => Completer<List<Question>>().future),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Annuler'), findsOneWidget);
    });

    testWidgets('success saves the quiz once and opens play', (tester) async {
      final response = Completer<List<Question>>();
      final app = await _openGenerating(
        tester,
        FakeAiQuizService(() => response.future),
      );

      response.complete(_aiQuestions);
      await tester.pumpAndSettle();

      final quiz = app.catalog.aiQuizzes.single;
      expect(app.session.quizId, quiz.id);
      expect(app.session.questions, hasLength(5));
      expect(find.text('Question 1/5'), findsOneWidget);
      expect(find.text(ContentSource.ai.notice), findsOneWidget);

      // Les pages IA sont retirées : seul l'accueil reste sous le jeu.
      app.navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('Accueil'), findsOneWidget);
    });

    testWidgets('a quiz from a prompt uses the title of the AI', (
      tester,
    ) async {
      final app = Dev3TestApp(
        aiService: FakeAiQuizService(() async => _aiQuestions)
          ..title = 'Les boucles en Dart',
      );
      app.ai.setPrompt('Les boucles');
      app.ai.selectLevel(Level.beginner);
      await app.ai.generate();
      await app.open(tester, AppRoutes.aiGenerating);

      final quiz = app.catalog.aiQuizzes.single;
      expect(quiz.title, 'Les boucles en Dart');
      expect(quiz.language, _aiQuestions.first.language);
      expect(find.text('Les boucles en Dart'), findsOneWidget);
    });

    testWidgets('works when the answer arrives before the page opens', (
      tester,
    ) async {
      final app = Dev3TestApp(
        aiService: FakeAiQuizService(() async => _aiQuestions),
      );
      app.ai.selectLanguage('Dart');
      app.ai.selectLevel(Level.beginner);
      await app.ai.generate();

      await app.open(tester, AppRoutes.aiGenerating);

      expect(app.catalog.aiQuizzes, hasLength(1));
      expect(find.text('Question 1/5'), findsOneWidget);
    });

    testWidgets('the user answers a question of the AI', (tester) async {
      final service = FakeAiQuizService(
        () async =>
            throw const AiClarification('Quel langage ?', ['Java', 'Python']),
      );
      final app = await _openGenerating(tester, service);
      expect(find.text('Quel langage ?'), findsOneWidget);

      // Une suggestion répond aussitôt ; ici, l'IA pose une autre question.
      service.onGenerate =
          () async => throw const AiClarification('Quelle notion ?');
      await _tap(tester, 'Python');
      expect(find.text('Quelle notion ?'), findsOneWidget);

      service.onGenerate = () async => _aiQuestions;
      await tester.enterText(find.byType(TextField), 'Les listes');
      await tester.pump();
      await _tap(tester, 'Continuer');

      expect(service.answers.last, [
        (question: 'Quel langage ?', answer: 'Python'),
        (question: 'Quelle notion ?', answer: 'Les listes'),
      ]);
      expect(app.catalog.aiQuizzes, hasLength(1));
      expect(find.text('Question 1/5'), findsOneWidget);
    });

    testWidgets('failure shows the error, then retry works', (tester) async {
      final service = FakeAiQuizService(
        () async => throw const AiQuizException('Serveur indisponible.'),
      );
      final app = await _openGenerating(tester, service);
      expect(find.text('Serveur indisponible.'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(app.catalog.aiQuizzes, isEmpty);

      service.onGenerate = () async => _aiQuestions;
      await _tap(tester, 'Réessayer');

      expect(service.requests, hasLength(2));
      expect(app.catalog.aiQuizzes, hasLength(1));
      expect(find.text('Question 1/5'), findsOneWidget);
    });

    testWidgets('the error page can go back', (tester) async {
      await _openGenerating(
        tester,
        FakeAiQuizService(
          () async => throw const AiQuizException('Serveur indisponible.'),
        ),
      );

      await _tap(tester, 'Retour');

      expect(find.text('Accueil'), findsOneWidget);
    });

    testWidgets('cancel goes back and saves nothing', (tester) async {
      final response = Completer<List<Question>>();
      final app = await _openGenerating(
        tester,
        FakeAiQuizService(() => response.future),
      );

      await _tap(tester, 'Annuler');
      expect(app.ai.isGenerating, isFalse);

      response.complete(_aiQuestions);
      await tester.pumpAndSettle();

      expect(app.catalog.aiQuizzes, isEmpty);
      expect(app.session.isActive, isFalse);
      expect(find.text('Accueil'), findsOneWidget);
    });

    testWidgets('the phone back button also cancels', (tester) async {
      final response = Completer<List<Question>>();
      final app = await _openGenerating(
        tester,
        FakeAiQuizService(() => response.future),
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(app.ai.isGenerating, isFalse);

      response.complete(_aiQuestions);
      await tester.pumpAndSettle();

      expect(app.catalog.aiQuizzes, isEmpty);
      expect(find.text('Accueil'), findsOneWidget);
    });
  });
}
