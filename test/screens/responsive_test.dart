import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/main.dart';
import 'package:qode/models/level.dart';
import 'package:qode/providers/ai_quiz_provider.dart';
import 'package:qode/providers/auth_provider.dart';
import 'package:qode/providers/course_provider.dart';
import 'package:qode/providers/history_provider.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';
import 'package:qode/providers/quiz_session_provider.dart';
import 'package:qode/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/course_test_data.dart';
import '../support/dev2_test_data.dart';

/// Opens every page of the real app. Flutter fails the test by itself when a
/// page is too small for its content.
void main() {
  const sizes = {
    'small phone': Size(320, 568),
    'Figma phone': Size(430, 932),
    'landscape phone': Size(844, 390),
  };
  const pages = {
    AppRoutes.onboarding: null,
    AppRoutes.login: null,
    AppRoutes.register: null,
    AppRoutes.home: null,
    AppRoutes.yourQuizzes: null,
    AppRoutes.leaderboard: null,
    AppRoutes.join: null,
    AppRoutes.quizFound: 'DART26',
    AppRoutes.play: null,
    AppRoutes.result: 'a1',
    AppRoutes.correction: 'a1',
    AppRoutes.history: null,
    AppRoutes.create: null,
    AppRoutes.share: 'DART26',
    AppRoutes.manageQuestions: 'DART26',
    AppRoutes.aiQuiz: 'Dart',
    AppRoutes.courses: null,
    AppRoutes.course: 'c1',
    AppRoutes.technology: 'JavaScript',
    AppRoutes.profile: null,
    AppRoutes.editProfile: null,
  };

  for (final MapEntry(key: sizeName, value: size) in sizes.entries) {
    for (final textScale in [1.0, 1.3]) {
      for (final MapEntry(key: route, value: argument) in pages.entries) {
        testWidgets('$route fits on a $sizeName, text x$textScale', (
          tester,
        ) async {
          final course = testCourse(
            title: 'Introduction aux réseaux informatiques et à la sécurité',
          );
          SharedPreferences.setMockInitialValues({
            CourseProvider.idsKey: '["c1"]',
            CourseProvider.keyOf('c1'): jsonEncode(course.toJson()),
          });
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await tester.pumpWidget(const QodeApp());
          final navigator = tester.state<NavigatorState>(
            find.byType(Navigator),
          );
          navigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
          await tester.pumpAndSettle();

          final context = tester.element(find.byType(HomeScreen));
          await context.read<AuthProvider>().register(
            name: 'Alexandrine Montgolfier-Desrochers',
            email: 'alexandrine.montgolfier@universite.test',
            password: 'secret1',
            confirmPassword: 'secret1',
          );
          if (!context.mounted) fail('Home was closed');
          context.read<HistoryProvider>().add(testAttempt());
          context.read<AiQuizProvider>().selectLanguage('Dart');
          context.read<QuizSessionProvider>().start(
            quizId: 'DART26',
            quizTitle: 'Dart – Débutant',
            questions: context.read<QuizCatalogProvider>().questionsOfQuiz(
              'DART26',
            ),
          );
          navigator.pushNamed(route, arguments: argument);
          await tester.pumpAndSettle();
          if (!context.mounted) fail('Home was closed');

          expect(tester.takeException(), isNull);

          // This page is empty until the user makes a quiz.
          if (route == AppRoutes.yourQuizzes) {
            final catalog = context.read<QuizCatalogProvider>();
            catalog.addAiQuiz(
              language: 'JavaScript',
              level: Level.intermediate,
              questions: catalog.questionsOfQuiz('JSCR26'),
            );
            await tester.pumpAndSettle();
            expect(find.text('Gérer'), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
        });
      }
    }
  }
}
