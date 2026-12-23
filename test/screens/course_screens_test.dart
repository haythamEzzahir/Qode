import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/course.dart';
import 'package:qode/services/course_service.dart';
import 'package:qode/widgets/qode_button.dart';

import '../support/course_test_data.dart';
import '../support/dev3_test_app.dart';
import '../support/dev3_test_data.dart';

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<(Dev3TestApp, FakeAiQuizService)> _openCourse(
  WidgetTester tester,
) async {
  final service = FakeAiQuizService(
    () async => buildQuestions(5, source: ContentSource.ai),
  );
  final app = Dev3TestApp(aiService: service);
  await app.courses.importPdf();
  await app.open(tester, AppRoutes.course, arguments: 'c1');
  return (app, service);
}

void main() {
  group('CoursesScreen', () {
    testWidgets('imports a PDF and opens the course', (tester) async {
      final answer = Completer<Course>();
      final app = Dev3TestApp(
        courses: testCourseProvider(onAnalyze: () => answer.future),
      );
      await app.open(tester, AppRoutes.courses);
      expect(find.text('Aucun cours pour le moment.'), findsOneWidget);

      await tester.tap(find.text('Importer un PDF'));
      await tester.pump();
      await tester.pump();
      expect(find.text('L’IA analyse votre cours…'), findsOneWidget);

      answer.complete(testCourse());
      await tester.pumpAndSettle();
      expect(find.text('1. Le modèle OSI'), findsOneWidget);

      app.navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('Réseaux • 3 parties'), findsOneWidget);
    });

    testWidgets('leaving during the analysis does not open the course', (
      tester,
    ) async {
      final answer = Completer<Course>();
      final app = Dev3TestApp(
        courses: testCourseProvider(onAnalyze: () => answer.future),
      );
      await app.open(tester, AppRoutes.courses);
      await tester.tap(find.text('Importer un PDF'));
      await tester.pump();
      app.navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      answer.complete(testCourse());
      await tester.pumpAndSettle();
      expect(find.text('Accueil'), findsOneWidget);
      expect(app.courses.courses, hasLength(1));
    });

    testWidgets('shows an error and allows another try', (tester) async {
      final app = Dev3TestApp(
        courses: testCourseProvider(
          onAnalyze: () async => throw const CourseException('Pas un cours.'),
        ),
      );
      await app.open(tester, AppRoutes.courses);
      await _tap(tester, 'Importer un PDF');
      expect(find.text('Pas un cours.'), findsOneWidget);
      expect(find.text('Importer un PDF'), findsOneWidget);
    });
  });

  group('CourseScreen', () {
    testWidgets('makes a quiz from one part', (tester) async {
      final (app, service) = await _openCourse(tester);
      QodeButton button() =>
          tester.widget(find.widgetWithText(QodeButton, 'Générer mon quiz'));
      expect(find.text('Choisissez au moins une partie.'), findsOneWidget);

      await _tap(tester, '2. TCP et UDP');
      expect(find.text('Choisissez un niveau.'), findsOneWidget);
      expect(button().onPressed, isNull);
      await _tap(tester, 'Débutant');
      await _tap(tester, 'Générer mon quiz');

      expect(service.courseParts.single.single.title, 'TCP et UDP');
      expect(app.catalog.aiQuizzes.single.title, 'TCP et UDP');
      expect(find.text('Question 1/5'), findsOneWidget);
    });

    testWidgets('makes a quiz from several parts, in the course order', (
      tester,
    ) async {
      final (_, service) = await _openCourse(tester);
      await _tap(tester, '3. Adressage IPv4');
      await _tap(tester, '1. Le modèle OSI');
      await _tap(tester, 'Avancé');
      await _tap(tester, 'Générer mon quiz');

      expect(service.courseParts.single.map((part) => part.title), [
        'Le modèle OSI',
        'Adressage IPv4',
      ]);
    });

    testWidgets('"Tout le cours" selects and clears every part', (
      tester,
    ) async {
      await _openCourse(tester);
      int checked() =>
          tester
              .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
              .where((tile) => tile.value!)
              .length;

      await _tap(tester, 'Tout le cours');
      expect(checked(), 4);
      await _tap(tester, '2. TCP et UDP');
      expect(checked(), 2);
      await _tap(tester, 'Tout le cours');
      expect(checked(), 4);
      await _tap(tester, 'Tout le cours');
      expect(checked(), 0);
    });

    testWidgets('deletes the course after a confirmation', (tester) async {
      final (app, _) = await _openCourse(tester);
      await _tap(tester, 'Supprimer ce cours');
      await _tap(tester, 'Annuler');
      expect(app.courses.courses, hasLength(1));

      await _tap(tester, 'Supprimer ce cours');
      await _tap(tester, 'Supprimer');
      expect(app.courses.courses, isEmpty);
      expect(find.text('Accueil'), findsOneWidget);
    });

    testWidgets('an unknown course shows a message', (tester) async {
      await Dev3TestApp().open(tester, AppRoutes.course, arguments: 'x');
      expect(find.text('Ce cours est introuvable.'), findsOneWidget);
    });
  });
}
