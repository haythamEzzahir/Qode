import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/data/demo_dataset.dart';
import 'package:qode/models/quiz_attempt.dart';
import 'package:qode/providers/auth_provider.dart';
import 'package:qode/providers/history_provider.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';
import 'package:qode/providers/quiz_session_provider.dart';
import 'package:qode/screens/home_screen.dart';

class _FixedHistoryProvider extends HistoryProvider {
  _FixedHistoryProvider(this._attempts);

  final List<QuizAttempt> _attempts;

  @override
  List<QuizAttempt> get attempts => _attempts;
}

Widget _app({HistoryProvider? history}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(
        create:
            (_) => QuizCatalogProvider(
              seedQuestions: seedQuestions,
              seedQuizzes: seedQuizzes,
            ),
      ),
      ChangeNotifierProvider.value(value: history ?? HistoryProvider()),
      ChangeNotifierProvider(create: (_) => QuizSessionProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: const HomeScreen(),
      routes: {
        AppRoutes.join: (_) => const Scaffold(body: Text('Join route')),
        AppRoutes.play: (_) => const Scaffold(body: Text('Play route')),
        AppRoutes.result: (_) => const Scaffold(body: Text('Result route')),
        AppRoutes.login: (_) => const Scaffold(body: Text('Login route')),
        AppRoutes.aiLanguage: (_) => const Scaffold(body: Text('AI route')),
        AppRoutes.leaderboard:
            (_) => const Scaffold(body: Text('Leaderboard route')),
      },
    ),
  );
}

void main() {
  testWidgets('Home shows greeting, featured quiz, actions and result', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final attempt = QuizAttempt(
      id: 'attempt-1',
      quizId: 'DART26',
      questions: seedQuestions.take(5).toList(),
      answers: const [1, 1, 1, 1, 1],
      date: DateTime(2026, 1, 13),
      score: 5,
    );

    await tester.pumpWidget(_app(history: _FixedHistoryProvider([attempt])));
    await tester.pumpAndSettle();

    expect(find.text('Bonjour'), findsOneWidget);
    expect(find.text('Quiz à la une'), findsOneWidget);
    expect(find.text('Dart – Débutant'), findsWidgets);
    expect(find.text('Vos quiz'), findsOneWidget);
    expect(find.text('Tout voir'), findsOneWidget);
    expect(find.text('Code quiz'), findsOneWidget);
    expect(find.text('Quiz IA'), findsOneWidget);
    expect(find.text('Résultat'), findsOneWidget);

    await tester.tap(find.text('Résultat'));
    await tester.pumpAndSettle();
    expect(find.text('Result route'), findsOneWidget);
  });

  testWidgets('Home starts the featured quiz and opens play', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dart – Débutant').first);
    await tester.pumpAndSettle();

    expect(find.text('Play route'), findsOneWidget);
  });

  testWidgets('Home navigates to join and AI routes', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Code quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Join route'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quiz IA'));
    await tester.pumpAndSettle();
    expect(find.text('AI route'), findsOneWidget);
  });
}
