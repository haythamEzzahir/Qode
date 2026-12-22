import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/models/quiz_attempt.dart';

Question testQuestion(
  int n, {
  String language = 'Dart',
  ContentSource source = ContentSource.manual,
}) {
  return Question(
    id: 'q$n',
    statement: 'Question numéro $n ?',
    options: ['Option A$n', 'Option B$n', 'Option C$n', 'Option D$n'],
    correctIndex: 1,
    explanation: 'Explication $n',
    language: language,
    level: Level.beginner,
    source: source,
  );
}

/// 4 correct out of 5: the last answer is wrong.
QuizAttempt testAttempt({
  String id = 'a1',
  String language = 'Dart',
  DateTime? date,
  List<int?> answers = const [1, 1, 1, 1, 0],
  int score = 4,
  ContentSource source = ContentSource.manual,
}) {
  return QuizAttempt(
    id: id,
    quizId: 'DART26',
    questions: [
      for (var n = 1; n <= answers.length; n++)
        testQuestion(n, language: language, source: source),
    ],
    answers: answers,
    date: date ?? DateTime(2026, 12, 21, 9, 5),
    score: score,
  );
}

void useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
