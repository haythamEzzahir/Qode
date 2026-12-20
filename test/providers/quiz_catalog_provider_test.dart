import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/models/question_draft.dart';
import 'package:qode/models/quiz.dart';
import 'package:qode/models/quiz_attempt.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';
import 'package:qode/services/quiz_code_generator.dart';

Question _question({
  String id = 'q1',
  String language = 'Dart',
  Level level = Level.beginner,
  ContentSource source = ContentSource.manual,
  String statement = 'Énoncé',
}) {
  return Question(
    id: id,
    statement: statement,
    options: const ['A', 'B', 'C', 'D'],
    correctIndex: 1,
    explanation: 'Explication',
    language: language,
    level: level,
    source: source,
  );
}

Quiz _quiz({
  String id = 'ABC234',
  String title = 'Quiz',
  String language = 'Dart',
  Level level = Level.beginner,
  List<String> questionIds = const [],
  ContentSource source = ContentSource.manual,
  DateTime? createdAt,
}) {
  return Quiz(
    id: id,
    title: title,
    language: language,
    level: level,
    questionIds: questionIds,
    source: source,
    createdAt: createdAt ?? DateTime(2026, 1, 1),
  );
}

QuestionDraft _draft({
  String statement = 'Nouvel énoncé',
  List<String> options = const ['A', 'B', 'C', 'D'],
  int? correctIndex = 2,
  String explanation = 'Nouvelle explication',
  String language = 'Dart',
  Level level = Level.beginner,
}) {
  return QuestionDraft(
    statement: statement,
    options: options,
    correctIndex: correctIndex,
    explanation: explanation,
    language: language,
    level: level,
  );
}

bool _isValidCode(String code) {
  if (code.length != QuizCodeGenerator.length) {
    return false;
  }
  for (final rune in code.runes) {
    if (!QuizCodeGenerator.alphabet.contains(String.fromCharCode(rune))) {
      return false;
    }
  }
  return true;
}

void main() {
  group('initial state and queries', () {
    test('sorts quizzes newest first and copies seed lists', () {
      final seedQuestions = [_question(id: 'q1')];
      final seedQuizzes = [
        _quiz(
          id: 'OLD234',
          questionIds: const ['q1'],
          createdAt: DateTime(2025),
        ),
        _quiz(id: 'NEW234', createdAt: DateTime(2026)),
      ];
      final provider = QuizCatalogProvider(
        seedQuestions: seedQuestions,
        seedQuizzes: seedQuizzes,
      );

      seedQuestions.add(_question(id: 'q2'));
      seedQuizzes.clear();

      expect(provider.questions.map((q) => q.id), ['q1']);
      expect(provider.quizzes.map((q) => q.id), ['NEW234', 'OLD234']);
    });

    test('exposes unmodifiable collections', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1')],
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['q1']),
        ],
      );

      expect(
        () => provider.questions.add(_question(id: 'q2')),
        throwsUnsupportedError,
      );
      expect(() => provider.quizzes.add(_quiz()), throwsUnsupportedError);
      expect(() => provider.aiQuizzes.add(_quiz()), throwsUnsupportedError);
      expect(() => provider.languages.add('Go'), throwsUnsupportedError);
      expect(
        () => provider.questionsOfQuiz('ABC234').add(_question()),
        throwsUnsupportedError,
      );
      expect(
        () => provider.filterQuestions(language: 'Dart').add(_question()),
        throwsUnsupportedError,
      );
    });

    test('questionsOfQuiz keeps link order and skips missing ids', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1'), _question(id: 'q2')],
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['q2', 'missing', 'q1']),
        ],
      );

      expect(provider.questionsOfQuiz('ABC234').map((q) => q.id), ['q2', 'q1']);
      expect(provider.questionsOfQuiz('UNKNOWN'), isEmpty);
      expect(provider.questionCountOf('ABC234'), 2);
      expect(provider.questionCountOf('UNKNOWN'), 0);
      expect(provider.findQuestionById('q2')?.id, 'q2');
      expect(provider.findQuestionById('missing'), isNull);
    });

    test('findByCode normalizes trim and case', () {
      final provider = QuizCatalogProvider(seedQuizzes: [_quiz(id: 'DART26')]);
      expect(provider.findByCode('  dart26 ')?.id, 'DART26');
      expect(provider.findByCode('NOPE99'), isNull);
      expect(provider.findByCode('   '), isNull);
    });

    test('languages are distinct, non-empty and sorted', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [
          _question(id: 'q1', language: 'Python'),
          _question(id: 'q2', language: 'Dart'),
          _question(id: 'q3', language: 'Python'),
          _question(id: 'q4', language: 'Java'),
        ],
      );
      expect(provider.languages, ['Dart', 'Java', 'Python']);
    });

    test('filterQuestions combines language, level and quizId', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [
          _question(id: 'q1', language: 'Dart', level: Level.beginner),
          _question(id: 'q2', language: 'Dart', level: Level.advanced),
          _question(id: 'q3', language: 'Java', level: Level.beginner),
        ],
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['q1', 'q2']),
        ],
      );

      expect(provider.filterQuestions(language: 'Dart').map((q) => q.id), [
        'q1',
        'q2',
      ]);
      expect(provider.filterQuestions(level: Level.advanced).map((q) => q.id), [
        'q2',
      ]);
      expect(
        provider
            .filterQuestions(quizId: 'ABC234', level: Level.beginner)
            .map((q) => q.id),
        ['q1'],
      );
      expect(provider.filterQuestions(language: 'Cobol'), isEmpty);
      expect(provider.filterQuestions(language: ''), hasLength(3));
      expect(
        provider.filterQuestions(language: null, level: null, quizId: null),
        hasLength(3),
      );
    });

    test('featuredQuiz picks newest manual quiz with an existing question', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1')],
        seedQuizzes: [
          _quiz(
            id: 'OLD234',
            questionIds: const ['q1'],
            createdAt: DateTime(2025),
          ),
          _quiz(id: 'NEW234', questionIds: const [], createdAt: DateTime(2026)),
        ],
      );
      expect(provider.featuredQuiz?.id, 'OLD234');
    });

    test('featuredQuiz falls back to newest quiz with a question', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1')],
        seedQuizzes: [
          _quiz(
            id: 'OLD234',
            source: ContentSource.ai,
            questionIds: const ['q1'],
            createdAt: DateTime(2025),
          ),
          _quiz(
            id: 'NEW234',
            questionIds: const ['missing'],
            createdAt: DateTime(2026),
          ),
        ],
      );
      expect(provider.featuredQuiz?.id, 'OLD234');
    });

    test('featuredQuiz is null when no quiz has an existing question', () {
      final provider = QuizCatalogProvider(
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['missing']),
        ],
      );
      expect(provider.featuredQuiz, isNull);
    });
  });

  group('addQuiz', () {
    test('creates a valid quiz, canonicalizes language and notifies', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1', language: 'Dart')],
      );
      var notifications = 0;
      provider.addListener(() => notifications++);

      final result = provider.addQuiz(
        title: '  Mon quiz  ',
        language: '  dart ',
        level: Level.advanced,
      );

      expect(result.errors, isEmpty);
      final quiz = result.quiz;
      expect(quiz, isNotNull);
      expect(quiz!.id, isNot('q1'));
      expect(_isValidCode(quiz.id), isTrue);
      expect(quiz.title, 'Mon quiz');
      expect(quiz.language, 'Dart');
      expect(quiz.level, Level.advanced);
      expect(quiz.source, ContentSource.manual);
      expect(quiz.questionIds, isEmpty);
      expect(provider.quizzes.first.id, quiz.id);
      expect(provider.quizzes, hasLength(1));
      expect(notifications, 1);
    });

    test('returns field errors and changes nothing on invalid input', () {
      final provider = QuizCatalogProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      final result = provider.addQuiz(title: '   ', language: '', level: null);

      expect(result.quiz, isNull);
      expect(result.errors.keys, containsAll(QuizField.values));
      expect(provider.quizzes, isEmpty);
      expect(notifications, 0);
    });

    test('rejects over-long title and language', () {
      final provider = QuizCatalogProvider();

      final tooLongTitle = provider.addQuiz(
        title: 'a' * 101,
        language: 'Dart',
        level: Level.beginner,
      );
      expect(tooLongTitle.errors.keys, [QuizField.title]);

      final tooLongLanguage = provider.addQuiz(
        title: 'Titre',
        language: 'a' * 31,
        level: Level.beginner,
      );
      expect(tooLongLanguage.errors.keys, [QuizField.language]);

      expect(provider.quizzes, isEmpty);
    });

    test('generates unique codes across multiple quizzes', () {
      final provider = QuizCatalogProvider();
      final codes = <String>{};
      for (var index = 0; index < 30; index++) {
        final result = provider.addQuiz(
          title: 'Quiz $index',
          language: 'Dart',
          level: Level.beginner,
        );
        final code = result.quiz!.id;
        expect(_isValidCode(code), isTrue);
        expect(codes.add(code), isTrue);
      }
      expect(provider.quizzes, hasLength(30));
    });
  });

  group('addQuestion', () {
    test('adds a trimmed question, links it and notifies', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1', language: 'Dart')],
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['q1']),
        ],
      );
      var notifications = 0;
      provider.addListener(() => notifications++);

      final errors = provider.addQuestion(
        'ABC234',
        _draft(
          statement: '  Nouvel énoncé  ',
          options: const [' A ', ' B ', ' C ', ' D '],
          correctIndex: 3,
          explanation: '  Nouvelle explication  ',
          language: '  dart ',
          level: Level.intermediate,
        ),
      );

      expect(errors, isEmpty);
      expect(provider.questions, hasLength(2));
      final added = provider.questions.last;
      expect(added.id, isNot('q1'));
      expect(added.statement, 'Nouvel énoncé');
      expect(added.options, ['A', 'B', 'C', 'D']);
      expect(added.correctIndex, 3);
      expect(added.explanation, 'Nouvelle explication');
      expect(added.language, 'Dart');
      expect(added.level, Level.intermediate);
      expect(added.source, ContentSource.manual);
      expect(provider.quizzes.single.questionIds, ['q1', added.id]);
      expect(provider.questionsOfQuiz('ABC234').map((q) => q.id), [
        'q1',
        added.id,
      ]);
      expect(notifications, 1);
    });

    test('keeps a new language spelling when it does not exist yet', () {
      final provider = QuizCatalogProvider(seedQuizzes: [_quiz(id: 'ABC234')]);
      final errors = provider.addQuestion(
        'ABC234',
        _draft(language: '  Kotlin  '),
      );
      expect(errors, isEmpty);
      expect(provider.questions.single.language, 'Kotlin');
    });

    test('returns validation errors without changing state', () {
      final provider = QuizCatalogProvider(seedQuizzes: [_quiz(id: 'ABC234')]);
      var notifications = 0;
      provider.addListener(() => notifications++);

      final errors = provider.addQuestion(
        'ABC234',
        _draft(
          statement: '  ',
          options: const ['A', 'a', '', 'D'],
          correctIndex: null,
          explanation: ' ',
          language: ' ',
        ),
      );

      expect(
        errors.keys,
        containsAll([
          QuestionField.statement,
          QuestionField.options,
          QuestionField.correctIndex,
          QuestionField.explanation,
          QuestionField.language,
        ]),
      );
      expect(provider.questions, isEmpty);
      expect(provider.quizzes.single.questionIds, isEmpty);
      expect(notifications, 0);
    });

    test('throws StateError for an unknown quiz', () {
      final provider = QuizCatalogProvider();
      expect(() => provider.addQuestion('UNKNOWN', _draft()), throwsStateError);
    });
  });

  group('updateQuestion', () {
    test('preserves id and source, replaces in place and notifies', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [
          _question(
            id: 'q1',
            source: ContentSource.ai,
            statement: 'Ancien énoncé',
            language: 'Dart',
          ),
        ],
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['q1']),
        ],
      );
      var notifications = 0;
      provider.addListener(() => notifications++);

      final errors = provider.updateQuestion(
        'q1',
        _draft(
          statement: '  Énoncé modifié  ',
          language: '  dart ',
          level: Level.advanced,
          correctIndex: 0,
        ),
      );

      expect(errors, isEmpty);
      expect(provider.questions, hasLength(1));
      final updated = provider.questions.single;
      expect(updated.id, 'q1');
      expect(updated.statement, 'Énoncé modifié');
      expect(updated.correctIndex, 0);
      expect(updated.level, Level.advanced);
      expect(updated.language, 'Dart');
      expect(updated.source, ContentSource.ai);
      expect(provider.quizzes.single.questionIds, ['q1']);
      expect(notifications, 1);
    });

    test('returns errors, leaves catalog unchanged and does not notify', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1')],
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['q1']),
        ],
      );
      var notifications = 0;
      provider.addListener(() => notifications++);

      final errors = provider.updateQuestion(
        'q1',
        _draft(options: const ['A', 'A', 'C', 'D']),
      );

      expect(errors.keys, [QuestionField.options]);
      expect(provider.findQuestionById('q1')?.statement, 'Énoncé');
      expect(notifications, 0);
    });

    test('throws StateError for an unknown question', () {
      final provider = QuizCatalogProvider();
      expect(
        () => provider.updateQuestion('missing', _draft()),
        throwsStateError,
      );
    });

    test('does not change an existing attempt snapshot (BR-05)', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1', statement: 'Ancien énoncé')],
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['q1']),
        ],
      );
      final attempt = QuizAttempt(
        id: 'attempt-1',
        quizId: 'ABC234',
        questions: provider.questionsOfQuiz('ABC234'),
        answers: const [1],
        date: DateTime(2026),
        score: 1,
      );

      provider.updateQuestion(
        'q1',
        _draft(statement: 'Énoncé modifié', language: 'Dart'),
      );
      provider.removeQuestion('ABC234', 'q1');

      expect(attempt.questions.single.statement, 'Ancien énoncé');
      expect(attempt.answers, [1]);
      expect(provider.findQuestionById('q1'), isNull);
    });
  });

  group('removeQuestion', () {
    test('unlinks from one quiz and keeps the question if still used', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1')],
        seedQuizzes: [
          _quiz(
            id: 'ABC234',
            questionIds: const ['q1'],
            createdAt: DateTime(2026, 1, 2),
          ),
          _quiz(
            id: 'DEF567',
            questionIds: const ['q1'],
            createdAt: DateTime(2026, 1, 1),
          ),
        ],
      );
      var notifications = 0;
      provider.addListener(() => notifications++);

      expect(provider.removeQuestion('ABC234', 'q1'), isTrue);
      expect(provider.quizzes.first.questionIds, isEmpty);
      expect(provider.questionCountOf('ABC234'), 0);
      expect(provider.findQuestionById('q1'), isNotNull);
      expect(provider.questionsOfQuiz('DEF567'), hasLength(1));
      expect(notifications, 1);
    });

    test('deletes the question when no quiz references it', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1')],
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['q1']),
        ],
      );
      var notifications = 0;
      provider.addListener(() => notifications++);

      expect(provider.removeQuestion('ABC234', 'q1'), isTrue);
      expect(provider.findQuestionById('q1'), isNull);
      expect(provider.questions, isEmpty);
      expect(provider.quizzes.single.questionIds, isEmpty);
      expect(provider.quizzes, hasLength(1));
      expect(notifications, 1);
    });

    test('returns false when the link does not exist', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1')],
        seedQuizzes: [
          _quiz(id: 'ABC234', questionIds: const ['q1']),
          _quiz(id: 'DEF567'),
        ],
      );
      var notifications = 0;
      provider.addListener(() => notifications++);

      expect(provider.removeQuestion('ABC234', 'other'), isFalse);
      expect(provider.removeQuestion('DEF567', 'q1'), isFalse);
      expect(provider.removeQuestion('UNKNOWN', 'q1'), isFalse);
      expect(provider.findQuestionById('q1'), isNotNull);
      expect(notifications, 0);
    });
  });

  group('addAiQuiz', () {
    test('creates an AI quiz, adds questions and notifies', () {
      final provider = QuizCatalogProvider(
        seedQuestions: [_question(id: 'q1', language: 'Dart')],
      );
      var notifications = 0;
      provider.addListener(() => notifications++);

      final aiQuestion = _question(
        id: 'ai-1',
        language: ' dart ',
        level: Level.intermediate,
        source: ContentSource.ai,
      );
      final quiz = provider.addAiQuiz(
        language: ' dart ',
        level: Level.intermediate,
        questions: [aiQuestion],
      );

      expect(_isValidCode(quiz.id), isTrue);
      expect(quiz.title, 'Quiz IA – Dart (Intermédiaire)');
      expect(quiz.language, 'Dart');
      expect(quiz.level, Level.intermediate);
      expect(quiz.source, ContentSource.ai);
      expect(quiz.questionIds, ['ai-1']);
      expect(provider.quizzes.first.id, quiz.id);
      expect(provider.aiQuizzes.map((q) => q.id), [quiz.id]);
      final stored = provider.findQuestionById('ai-1');
      expect(stored, isNotNull);
      expect(stored!.source, ContentSource.ai);
      expect(stored.language, 'Dart');
      expect(provider.questionsOfQuiz(quiz.id).single.id, 'ai-1');
      expect(notifications, 1);
    });

    test('rejects empty list, invalid question and blank language', () {
      final provider = QuizCatalogProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      expect(
        () => provider.addAiQuiz(
          language: 'Dart',
          level: Level.beginner,
          questions: const [],
        ),
        throwsArgumentError,
      );
      expect(
        () => provider.addAiQuiz(
          language: ' ',
          level: Level.beginner,
          questions: [_question(id: 'ai-1')],
        ),
        throwsArgumentError,
      );
      expect(
        () => provider.addAiQuiz(
          language: 'Dart',
          level: Level.beginner,
          questions: [
            Question(
              id: 'ai-bad',
              statement: 'Énoncé',
              options: const ['A', 'A', 'B', 'C'],
              correctIndex: 0,
              explanation: 'Explication',
              language: 'Dart',
              level: Level.beginner,
              source: ContentSource.ai,
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(provider.quizzes, isEmpty);
      expect(provider.questions, isEmpty);
      expect(notifications, 0);
    });
  });
}
