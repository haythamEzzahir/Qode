import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/data/demo_dataset.dart';
import 'package:qode/data/technologies.dart';
import 'package:qode/providers/auth_provider.dart';
import 'package:qode/providers/course_provider.dart';
import 'package:qode/providers/history_provider.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';
import 'package:qode/providers/quiz_session_provider.dart';
import 'package:qode/screens/home_screen.dart';

import '../support/course_test_data.dart';

Widget _app({CourseProvider? courses}) {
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
      ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ChangeNotifierProvider(create: (_) => courses ?? testCourseProvider()),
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
        AppRoutes.aiQuiz: (_) => const Scaffold(body: Text('AI route')),
        AppRoutes.courses: (_) => const Scaffold(body: Text('Courses route')),
        AppRoutes.course:
            (context) => Scaffold(
              body: Text(
                'Course ${ModalRoute.of(context)!.settings.arguments}',
              ),
            ),
        AppRoutes.create: (_) => const Scaffold(body: Text('Create route')),
        AppRoutes.profile: (_) => const Scaffold(body: Text('Profile route')),
        AppRoutes.technology:
            (context) => Scaffold(
              body: Text(
                'Technology ${ModalRoute.of(context)!.settings.arguments}',
              ),
            ),
        AppRoutes.leaderboard:
            (_) => const Scaffold(body: Text('Leaderboard route')),
      },
    ),
  );
}

void main() {
  testWidgets('Home shows greeting, featured quiz and every technology', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Bonjour'), findsOneWidget);
    expect(find.text('Quiz à la une'), findsOneWidget);
    expect(find.text('Dart – Débutant'), findsOneWidget);
    expect(find.text('Code quiz'), findsOneWidget);
    expect(find.text('Technologies'), findsOneWidget);
    expect(find.text('Vos quiz'), findsNothing);
    for (final technology in technologies) {
      expect(find.text(technology), findsWidgets, reason: technology);
    }
    expect(find.text('3 quiz'), findsNWidgets(technologies.length));
    expect(find.text('Quiz IA'), findsOneWidget);
    expect(find.text('Créer un quiz'), findsOneWidget);

    await tester.tap(find.text('Python'));
    await tester.pumpAndSettle();
    expect(find.text('Technology Python'), findsOneWidget);
  });

  testWidgets('Home opens the profile and quiz creation', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    await tester.tap(find.byTooltip('Mon profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profile route'), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profile route'), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Créer un quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Create route'), findsOneWidget);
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

  testWidgets('Home opens the import, then shows the courses', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final courses = testCourseProvider();
    await tester.pumpWidget(_app(courses: courses));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Importer un cours'));
    await tester.pumpAndSettle();
    expect(find.text('Courses route'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();

    await courses.importPdf();
    await tester.pumpAndSettle();
    expect(find.text('Tous mes cours'), findsOneWidget);
    await tester.tap(find.text('Les réseaux'));
    await tester.pumpAndSettle();
    expect(find.text('Course c1'), findsOneWidget);
  });
}
