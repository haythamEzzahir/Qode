import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/question_draft.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';
import 'package:qode/providers/quiz_session_provider.dart';

import '../support/dev3_test_data.dart';

/// Returns a session already started with [count] questions.
QuizSessionProvider _startedSession(int count) {
  return QuizSessionProvider()..start(
    quizId: 'ABC234',
    quizTitle: 'Quiz de test',
    questions: buildQuestions(count),
  );
}

void main() {
  group('start', () {
    test('a new provider has no session', () {
      final session = QuizSessionProvider();

      expect(session.quizId, isNull);
      expect(session.quizTitle, isNull);
      expect(session.questions, isEmpty);
      expect(session.answers, isEmpty);
      expect(session.progress, 0);
      expect(session.isActive, isFalse);
      expect(session.isFinished, isFalse);
      expect(session.canSubmit, isFalse);
    });

    test('opens the first question with no answers', () {
      final session = _startedSession(3);

      expect(session.quizId, 'ABC234');
      expect(session.quizTitle, 'Quiz de test');
      expect(session.questions, hasLength(3));
      expect(session.answers, [null, null, null]);
      expect(session.currentIndex, 0);
      expect(session.isActive, isTrue);
      expect(session.isFinished, isFalse);
    });

    test('rejects a quiz without questions (BR-14)', () {
      final session = QuizSessionProvider();

      expect(
        () => session.start(quizId: 'X', quizTitle: 'X', questions: const []),
        throwsArgumentError,
      );
      expect(session.isActive, isFalse);
    });

    test('replaces the previous session', () {
      final session = _startedSession(3);
      session.answer(1);
      session.next();

      session.start(
        quizId: 'NEW234',
        quizTitle: 'Nouveau',
        questions: buildQuestions(2),
      );

      expect(session.quizId, 'NEW234');
      expect(session.currentIndex, 0);
      expect(session.answers, [null, null]);
    });
  });

  group('answer', () {
    test('a new choice replaces the old one', () {
      final session = _startedSession(2);

      session.answer(0);
      session.answer(3);

      expect(session.answers, [3, null]);
    });

    test('ignores an invalid option', () {
      final session = _startedSession(1);

      session.answer(-1);
      session.answer(4);

      expect(session.answers, [null]);
    });

    test('does nothing without a session', () {
      final session = QuizSessionProvider();

      session.answer(1);

      expect(session.answers, isEmpty);
    });
  });

  group('navigation', () {
    test('next and previous stay inside the quiz', () {
      final session = _startedSession(2);

      session.previous();
      expect(session.currentIndex, 0);

      session.next();
      session.next();
      expect(session.currentIndex, 1);
    });

    test('goTo clamps the index', () {
      final session = _startedSession(3);

      session.goTo(99);
      expect(session.currentIndex, 2);

      session.goTo(-5);
      expect(session.currentIndex, 0);
    });

    test('keeps the answers when moving between questions', () {
      final session = _startedSession(2);

      session.answer(2);
      session.next();
      session.previous();

      expect(session.answers, [2, null]);
    });
  });

  group('progress', () {
    test('counts the answered questions', () {
      final session = _startedSession(4);

      session.answer(1);

      expect(session.answeredCount, 1);
      expect(session.progress, 0.25);
    });

    test('lists the unanswered question numbers from 1 (BR-04)', () {
      final session = _startedSession(3);

      session.goTo(1);
      session.answer(0);

      expect(session.unansweredNumbers, [1, 3]);
    });
  });

  group('submit', () {
    test('is blocked while a question is unanswered (BR-04)', () {
      final session = _startedSession(2);
      session.answer(1);

      expect(session.canSubmit, isFalse);
      expect(session.submit, throwsStateError);
      expect(session.isActive, isTrue);
    });

    test('builds an attempt with the score: 4 of 5 is 80 % (BR-03)', () {
      final session = _startedSession(5);
      for (var index = 0; index < 5; index++) {
        session.goTo(index);
        // Option 1 is right. Only the last question gets a wrong answer.
        session.answer(index == 4 ? 0 : 1);
      }

      expect(session.canSubmit, isTrue);
      final attempt = session.submit();

      expect(attempt.id, isNotEmpty);
      expect(attempt.quizId, 'ABC234');
      expect(attempt.answers, [1, 1, 1, 1, 0]);
      expect(attempt.score, 4);
      expect(attempt.percent, 80);
      expect(session.isActive, isFalse);
      expect(session.isFinished, isTrue);
    });

    test('works only once per session (BR-14)', () {
      final session = _startedSession(1)..answer(1);

      session.submit();

      expect(session.canSubmit, isFalse);
      expect(session.submit, throwsStateError);
    });

    test('a finished session cannot be changed', () {
      final session = _startedSession(2);
      session.answer(1);
      session.next();
      session.answer(1);
      session.submit();

      session.answer(3);
      session.goTo(0);

      expect(session.answers, [1, 1]);
      expect(session.currentIndex, 1);
    });
  });

  test('editing the catalog never changes the session or attempt (BR-05)', () {
    final questions = buildQuestions(1);
    final catalog = QuizCatalogProvider(
      seedQuestions: questions,
      seedQuizzes: [buildQuiz(questions: questions)],
    );
    final session =
        QuizSessionProvider()..start(
          quizId: 'ABC234',
          quizTitle: 'Quiz de test',
          questions: catalog.questionsOfQuiz('ABC234'),
        );

    // Edit the question while the quiz is in progress.
    final errors = catalog.updateQuestion(
      'q1',
      const QuestionDraft(
        statement: 'Énoncé modifié',
        options: ['1', '2', '3', '4'],
        correctIndex: 3,
        explanation: 'Modifiée',
        language: 'Dart',
      ),
    );
    expect(errors, isEmpty);
    expect(session.questions.single.statement, 'Énoncé 1');

    session.answer(1);
    final attempt = session.submit();
    catalog.removeQuestion('ABC234', 'q1');

    expect(attempt.questions.single.statement, 'Énoncé 1');
    expect(attempt.score, 1);
  });

  test('the list given to start is copied', () {
    final questions = buildQuestions(2);
    final session =
        QuizSessionProvider()
          ..start(quizId: 'X', quizTitle: 'X', questions: questions);

    questions.clear();

    expect(session.questions, hasLength(2));
  });

  test('questions and answers cannot be modified from outside', () {
    final session = _startedSession(1);

    expect(() => session.questions.clear(), throwsUnsupportedError);
    expect(() => session.answers[0] = 1, throwsUnsupportedError);
  });

  test('reset clears everything', () {
    final session = _startedSession(2)..answer(1);

    session.reset();

    expect(session.quizId, isNull);
    expect(session.quizTitle, isNull);
    expect(session.questions, isEmpty);
    expect(session.answers, isEmpty);
    expect(session.isActive, isFalse);
    expect(session.isFinished, isFalse);
  });

  test('every change notifies the screens', () {
    final session = QuizSessionProvider();
    var notifications = 0;
    session.addListener(() => notifications++);

    session.start(quizId: 'X', quizTitle: 'X', questions: buildQuestions(2));
    session.answer(1);
    session.next();
    session.previous();
    session.goTo(1);
    session.answer(1);
    session.submit();
    session.reset();

    expect(notifications, 8);
  });
}
