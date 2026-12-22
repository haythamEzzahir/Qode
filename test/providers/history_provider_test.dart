import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/models/question_draft.dart';
import 'package:qode/models/quiz.dart';
import 'package:qode/models/quiz_attempt.dart';
import 'package:qode/providers/history_provider.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';

Question _question(String id, {String language = 'Dart'}) {
  return Question(
    id: id,
    statement: 'Énoncé $id',
    options: const ['A', 'B', 'C', 'D'],
    correctIndex: 1,
    explanation: 'Explication',
    language: language,
    level: Level.beginner,
  );
}

QuizAttempt _attempt(
  String id, {
  int score = 4,
  int total = 5,
  String language = 'Dart',
  DateTime? date,
}) {
  return QuizAttempt(
    id: id,
    quizId: 'DART26',
    questions: [
      for (var i = 0; i < total; i++) _question('$id-q$i', language: language),
    ],
    answers: List<int?>.filled(total, 1),
    date: date ?? DateTime(2026, 12, 21, 10),
    score: score,
  );
}

void main() {
  test('starts empty with null indicators', () {
    final history = HistoryProvider();

    expect(history.attempts, isEmpty);
    expect(history.count, 0);
    expect(history.averagePercent, isNull);
    expect(history.bestPercent, isNull);
    expect(history.languages, isEmpty);
    expect(history.filter(), isEmpty);
  });

  test('add keeps the newest attempt first and notifies', () {
    final history = HistoryProvider();
    var notified = 0;
    history.addListener(() => notified++);

    history.add(_attempt('a1', date: DateTime(2026, 12, 20)));
    history.add(_attempt('a2', date: DateTime(2026, 12, 21)));

    expect(history.attempts.map((attempt) => attempt.id), ['a2', 'a1']);
    expect(history.count, 2);
    expect(notified, 2);
  });

  test('an attempt with an older date is placed after newer ones', () {
    final history = HistoryProvider();

    history.add(_attempt('new', date: DateTime(2026, 12, 21)));
    history.add(_attempt('old', date: DateTime(2026, 12, 1)));

    expect(history.attempts.map((attempt) => attempt.id), ['new', 'old']);
  });

  test('the last added comes first when dates are equal', () {
    final history = HistoryProvider();
    final date = DateTime(2026, 12, 21);

    history.add(_attempt('first', date: date));
    history.add(_attempt('second', date: date));

    expect(history.attempts.first.id, 'second');
  });

  test('adding the same id twice keeps one attempt and notifies once', () {
    final history = HistoryProvider();
    var notified = 0;
    history.addListener(() => notified++);
    final attempt = _attempt('a1');

    history.add(attempt);
    history.add(attempt);
    history.add(_attempt('a1', score: 0));

    expect(history.count, 1);
    expect(history.attempts.single.score, 4);
    expect(notified, 1);
  });

  test('average and best percent use every attempt', () {
    final history = HistoryProvider();

    history.add(_attempt('a1', score: 4)); // 80 %
    history.add(_attempt('a2', score: 2)); // 40 %
    history.add(_attempt('a3', score: 5)); // 100 %

    expect(history.averagePercent, closeTo(220 / 3, 1e-9));
    expect(history.bestPercent, 100);
  });

  test('languages are distinct, non-empty and sorted', () {
    final history = HistoryProvider();

    history.add(_attempt('a1', language: 'Python'));
    history.add(_attempt('a2', language: 'Dart'));
    history.add(_attempt('a3', language: 'Python'));
    history.add(_attempt('a4', total: 0));

    expect(history.languages, ['Dart', 'Python']);
  });

  test('findById returns the attempt or null', () {
    final history = HistoryProvider()..add(_attempt('a1'));

    expect(history.findById('a1')?.id, 'a1');
    expect(history.findById('missing'), isNull);
  });

  test('filter by language, case-insensitive; blank or null returns all', () {
    final history =
        HistoryProvider()
          ..add(_attempt('a1', language: 'Dart'))
          ..add(_attempt('a2', language: 'Python'));

    expect(history.filter(language: 'Dart').map((a) => a.id), ['a1']);
    expect(history.filter(language: ' python ').map((a) => a.id), ['a2']);
    expect(history.filter(language: 'Java'), isEmpty);
    expect(history.filter(language: '').length, 2);
    expect(history.filter().length, 2);
  });

  test('exposed lists are unmodifiable', () {
    final history = HistoryProvider()..add(_attempt('a1'));

    expect(() => history.attempts.clear(), throwsUnsupportedError);
    expect(() => history.languages.clear(), throwsUnsupportedError);
    expect(
      () => history.filter(language: 'Dart').clear(),
      throwsUnsupportedError,
    );
  });

  test(
    'editing or deleting catalog questions never changes a saved attempt',
    () {
      final original = _question('q1');
      final catalog = QuizCatalogProvider(
        seedQuestions: [original],
        seedQuizzes: [
          Quiz(
            id: 'ABC234',
            title: 'Quiz',
            language: 'Dart',
            level: Level.beginner,
            questionIds: const ['q1'],
            createdAt: DateTime(2026, 12, 20),
          ),
        ],
      );
      final history = HistoryProvider();
      history.add(
        QuizAttempt(
          id: 'a1',
          quizId: 'ABC234',
          questions: catalog.questionsOfQuiz('ABC234'),
          answers: const [1],
          date: DateTime(2026, 12, 21),
          score: 1,
        ),
      );

      final errors = catalog.updateQuestion(
        'q1',
        const QuestionDraft(
          statement: 'Nouvel énoncé',
          options: ['W', 'X', 'Y', 'Z'],
          correctIndex: 3,
          explanation: 'Nouvelle explication',
          language: 'Dart',
        ),
      );
      expect(errors, isEmpty);
      catalog.removeQuestion('ABC234', 'q1');

      final saved = history.findById('a1')!;
      expect(saved.questions.single.statement, 'Énoncé q1');
      expect(saved.questions.single.options, ['A', 'B', 'C', 'D']);
      expect(saved.questions.single.correctIndex, 1);
      expect(saved.answers, [1]);
      expect(saved.score, 1);
    },
  );
}
