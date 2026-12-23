import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/data/demo_dataset.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/quiz_attempt.dart';
import 'package:qode/providers/auth_provider.dart';
import 'package:qode/providers/history_provider.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';
import 'package:qode/providers/quiz_session_provider.dart';
import 'package:qode/screens/your_quizzes_screen.dart';

class _FixedHistoryProvider extends HistoryProvider {
  _FixedHistoryProvider(this._attempts);

  final List<QuizAttempt> _attempts;

  @override
  List<QuizAttempt> get attempts => _attempts;
}

Widget _app({HistoryProvider? history, QuizCatalogProvider? catalog}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(
        create:
            (_) =>
                catalog ??
                QuizCatalogProvider(
                  seedQuestions: seedQuestions,
                  seedQuizzes: seedQuizzes,
                ),
      ),
      ChangeNotifierProvider.value(value: history ?? HistoryProvider()),
      ChangeNotifierProvider(create: (_) => QuizSessionProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: const YourQuizzesScreen(),
      routes: {
        AppRoutes.home: (_) => const Scaffold(body: Text('Home route')),
        AppRoutes.leaderboard:
            (_) => const Scaffold(body: Text('Leaderboard route')),
        AppRoutes.create: (_) => const Scaffold(body: Text('Create route')),
        AppRoutes.manageQuestions:
            (_) => const Scaffold(body: Text('Manage route')),
        AppRoutes.play: (_) => const Scaffold(body: Text('Play route')),
        AppRoutes.result: (_) => const Scaffold(body: Text('Result route')),
        AppRoutes.aiLanguage: (_) => const Scaffold(body: Text('AI route')),
      },
    ),
  );
}

/// The built-in quizzes plus one quiz made by the user.
({QuizCatalogProvider catalog, String quizId}) _withPersonalQuiz() {
  final catalog = QuizCatalogProvider(
    seedQuestions: seedQuestions,
    seedQuizzes: seedQuizzes,
  );
  final quiz = catalog.addAiQuiz(
    language: 'Dart',
    level: Level.beginner,
    questions: seedQuestions.take(5).toList(),
  );
  return (catalog: catalog, quizId: quiz.id);
}

const _title = 'Quiz IA – Dart (Débutant)';

QuizAttempt _attempt(String quizId) {
  return QuizAttempt(
    id: 'attempt-1',
    quizId: quizId,
    questions: seedQuestions.take(5).toList(),
    answers: const [1, 1, 1, 1, 1],
    date: DateTime(2026, 1, 13),
    score: 5,
  );
}

void main() {
  testWidgets('Your quizzes shows the empty state and opens create', (
    tester,
  ) async {
    await tester.pumpWidget(_app(catalog: QuizCatalogProvider()));
    await tester.pumpAndSettle();

    expect(find.textContaining('aucun quiz'), findsOneWidget);

    await tester.tap(find.text('Créer un quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Create route'), findsOneWidget);
  });

  testWidgets('Built-in quizzes are not listed as your quizzes', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.textContaining('aucun quiz'), findsOneWidget);
    expect(find.text('Dart – Débutant'), findsNothing);
  });

  testWidgets('Your quizzes shows quiz details and result action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final (:catalog, :quizId) = _withPersonalQuiz();
    await tester.pumpWidget(
      _app(
        catalog: catalog,
        history: _FixedHistoryProvider([_attempt(quizId)]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(_title), findsOneWidget);
    expect(find.text('Dart – Débutant'), findsNothing);
    expect(find.text('5 questions'), findsWidgets);
    expect(find.text('Résultat'), findsOneWidget);
    expect(find.text('Gérer'), findsWidgets);

    await tester.tap(find.text('Résultat'));
    await tester.pumpAndSettle();

    expect(find.text('Result route'), findsOneWidget);
  });

  testWidgets('Your quizzes opens manage questions for a quiz', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(catalog: _withPersonalQuiz().catalog));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gérer').first);
    await tester.pumpAndSettle();

    expect(find.text('Manage route'), findsOneWidget);
  });

  testWidgets('Your quizzes starts a quiz and opens play', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(catalog: _withPersonalQuiz().catalog));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();

    expect(find.text('Play route'), findsOneWidget);
  });
}
