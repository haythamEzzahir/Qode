import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/models/question.dart';
import 'package:qode/models/quiz.dart';
import 'package:qode/models/quiz_attempt.dart';
import 'package:qode/providers/ai_quiz_provider.dart';
import 'package:qode/providers/course_provider.dart';
import 'package:qode/providers/history_provider.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';
import 'package:qode/providers/quiz_session_provider.dart';
import 'package:qode/screens/ai_generating_screen.dart';
import 'package:qode/screens/ai_quiz_screen.dart';
import 'package:qode/screens/course_screen.dart';
import 'package:qode/screens/courses_screen.dart';
import 'package:qode/screens/enter_code_screen.dart';
import 'package:qode/screens/play_screen.dart';
import 'package:qode/screens/quiz_found_screen.dart';

import 'course_test_data.dart';
import 'dev3_test_data.dart';

/// Remembers the attempts it receives, so tests can count them.
class RecordingHistoryProvider extends HistoryProvider {
  final List<QuizAttempt> added = [];

  @override
  void add(QuizAttempt attempt) => added.add(attempt);
}

/// A small app with the real Dev 3 screens and providers.
///
/// Home and Result belong to other members, so simple texts replace them.
class Dev3TestApp {
  Dev3TestApp({
    List<Question> questions = const [],
    List<Quiz> quizzes = const [],
    FakeAiQuizService? aiService,
    CourseProvider? courses,
  }) : courses = courses ?? testCourseProvider(),
       catalog = QuizCatalogProvider(
         seedQuestions: questions,
         seedQuizzes: quizzes,
       ),
       ai = AiQuizProvider(
         service: aiService ?? FakeAiQuizService(() async => []),
       );

  final QuizCatalogProvider catalog;
  final AiQuizProvider ai;
  final CourseProvider courses;
  final QuizSessionProvider session = QuizSessionProvider();
  final RecordingHistoryProvider history = RecordingHistoryProvider();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey();

  /// Shows the home page, then opens [route] above it.
  Future<void> open(
    WidgetTester tester,
    String route, {
    Object? arguments,
    bool settle = true,
  }) async {
    // Same size as a phone.
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: catalog),
          ChangeNotifierProvider.value(value: ai),
          ChangeNotifierProvider.value(value: courses),
          ChangeNotifierProvider.value(value: session),
          ChangeNotifierProvider<HistoryProvider>.value(value: history),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          theme: AppTheme.light(),
          initialRoute: AppRoutes.home,
          onGenerateRoute: _onGenerateRoute,
          onGenerateInitialRoutes:
              (name) => [_onGenerateRoute(RouteSettings(name: name))],
        ),
      ),
    );
    navigatorKey.currentState!.pushNamed(route, arguments: arguments);
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      // A loading animation never ends, so pumpAndSettle would never return.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Route<void> _onGenerateRoute(RouteSettings settings) {
    final arguments = settings.arguments;
    final page = switch (settings.name) {
      AppRoutes.join => const EnterCodeScreen(),
      AppRoutes.quizFound => QuizFoundScreen(code: arguments! as String),
      AppRoutes.play => const PlayScreen(),
      AppRoutes.aiQuiz => AiQuizScreen(language: arguments as String?),
      AppRoutes.courses => const CoursesScreen(),
      AppRoutes.course => CourseScreen(courseId: arguments! as String),
      AppRoutes.aiGenerating => const AiGeneratingScreen(),
      AppRoutes.result => Scaffold(body: Text('Résultat $arguments')),
      _ => const Scaffold(body: Text('Accueil')),
    };
    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }
}
