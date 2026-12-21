import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/models/quiz.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';
import 'package:qode/widgets/quiz_form_fields.dart';

const String testQuizId = 'ABC234';

Question testQuestion(
  String id, {
  ContentSource source = ContentSource.manual,
}) {
  return Question(
    id: id,
    statement: 'Énoncé $id',
    options: const ['Un', 'Deux', 'Trois', 'Quatre'],
    correctIndex: 1,
    explanation: 'Explication $id',
    language: 'Dart',
    level: Level.beginner,
    source: source,
  );
}

QuizCatalogProvider testCatalog([List<Question> questions = const []]) {
  return QuizCatalogProvider(
    seedQuestions: questions,
    seedQuizzes: [
      Quiz(
        id: testQuizId,
        title: 'Mon quiz',
        language: 'Dart',
        level: Level.beginner,
        questionIds: [for (final question in questions) question.id],
        createdAt: DateTime(2026),
      ),
    ],
  );
}

/// Opens [screen] on top of a start page. Other routes only show their name.
Future<void> pumpScreen(
  WidgetTester tester, {
  required QuizCatalogProvider catalog,
  required Widget screen,
}) async {
  tester.view.physicalSize = const Size(420, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: catalog,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder:
              (context) => Scaffold(
                body: TextButton(
                  onPressed:
                      () => Navigator.of(context).push(
                        MaterialPageRoute<Object?>(builder: (_) => screen),
                      ),
                  child: const Text('Départ'),
                ),
              ),
        ),
        onGenerateRoute:
            (settings) => MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => Scaffold(body: Text('Route ${settings.name}')),
            ),
      ),
    ),
  );
  await tester.tap(find.text('Départ'));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Finder labeledField(String label) =>
    find.widgetWithText(LabeledTextField, label);

Finder optionField(int number) =>
    find.widgetWithText(TextField, 'Option $number');

Future<void> fillQuestion(
  WidgetTester tester, {
  String statement = 'Nouvel énoncé',
  List<String> options = const ['A', 'B', 'C', 'D'],
}) async {
  await tester.enterText(labeledField('Question du quiz'), statement);
  for (var i = 0; i < options.length; i++) {
    await tester.enterText(optionField(i + 1), options[i]);
  }
  await tester.enterText(labeledField('Explication'), 'Parce que.');
  await tester.tap(find.byTooltip('Bonne réponse : option 2'));
  await tester.pumpAndSettle();
}

/// Records calls sent to the phone (clipboard, share menu).
List<MethodCall> mockChannel(
  WidgetTester tester,
  MethodChannel channel, {
  Object? result,
}) {
  final calls = <MethodCall>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
    call,
  ) async {
    calls.add(call);
    return result;
  });
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      null,
    ),
  );
  return calls;
}
