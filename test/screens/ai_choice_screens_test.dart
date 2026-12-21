import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/widgets/qode_button.dart';

import '../support/dev3_test_app.dart';
import '../support/dev3_test_data.dart';

final _aiQuestions = buildQuestions(5, source: ContentSource.ai);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// The "generate" button of the level screen.
QodeButton _generateButton(WidgetTester tester) {
  return tester.widget<QodeButton>(
    find.widgetWithText(QodeButton, 'Générer un nouveau quiz'),
  );
}

void main() {
  group('AiLanguageScreen', () {
    testWidgets('shows the languages of the subject', (tester) async {
      await Dev3TestApp().open(tester, AppRoutes.aiLanguage);

      for (final language in ['Dart', 'Python', 'Java', 'JavaScript', 'C']) {
        expect(find.text(language), findsOneWidget, reason: language);
      }
      await tester.scrollUntilVisible(find.text('SQL'), 100);
      expect(find.text('SQL'), findsOneWidget);
    });

    testWidgets('selects the language and opens the level page', (
      tester,
    ) async {
      final app = Dev3TestApp();
      await app.open(tester, AppRoutes.aiLanguage);

      await _tap(tester, 'Python');

      expect(app.ai.language, 'Python');
      expect(find.text('Quiz IA – Python'), findsOneWidget);
    });
  });

  group('AiLevelScreen', () {
    testWidgets('enables the button once a level is chosen', (tester) async {
      final app = Dev3TestApp()..ai.selectLanguage('Dart');
      await app.open(tester, AppRoutes.aiLevel, arguments: 'Dart');
      expect(_generateButton(tester).onPressed, isNull);

      await _tap(tester, 'Intermédiaire');

      expect(app.ai.level, Level.intermediate);
      expect(_generateButton(tester).onPressed, isNotNull);
    });

    testWidgets('changes the number of questions', (tester) async {
      final app = Dev3TestApp()..ai.selectLanguage('Dart');
      await app.open(tester, AppRoutes.aiLevel, arguments: 'Dart');

      await _tap(tester, '15');

      expect(app.ai.count, 15);
    });

    testWidgets('shows an empty state without saved AI quizzes (BR-07)', (
      tester,
    ) async {
      final manual = buildQuiz(title: 'Quiz manuel');
      final app = Dev3TestApp(quizzes: [manual]);
      await app.open(tester, AppRoutes.aiLevel, arguments: 'Dart');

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
      await app.open(tester, AppRoutes.aiLevel, arguments: 'Dart');
      expect(find.text('Aucun quiz IA enregistré.'), findsNothing);

      await tester.scrollUntilVisible(find.text('Quiz IA enregistré'), 100);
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
      await app.open(tester, AppRoutes.aiLevel, arguments: 'Dart');

      await tester.scrollUntilVisible(find.text('Quiz vide'), 100);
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
      final app =
          Dev3TestApp(aiService: service)
            ..ai.selectLanguage('Dart')
            ..ai.selectLevel(Level.beginner);
      await app.open(tester, AppRoutes.aiLevel, arguments: 'Dart');

      final button = _generateButton(tester);
      button.onPressed!();
      button.onPressed!();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(service.requests, hasLength(1));

      // One back is enough to return to the level page.
      await _tap(tester, 'Annuler');
      expect(find.text('Générer un nouveau quiz'), findsOneWidget);
    });
  });
}
