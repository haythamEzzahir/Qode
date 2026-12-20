import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/models/question_draft.dart';
import 'package:qode/services/question_validator.dart';

QuestionDraft _validDraft() {
  return const QuestionDraft(
    statement: 'Quel mot-clé déclare une constante en Dart ?',
    options: ['var', 'final', 'static', 'late'],
    correctIndex: 1,
    explanation: 'final affecte une valeur unique non réassignable.',
    language: 'Dart',
    level: Level.beginner,
  );
}

void main() {
  group('QuestionValidator.validate (BR-01, BR-02)', () {
    test('returns no error for a valid draft', () {
      expect(QuestionValidator.validate(_validDraft()), isEmpty);
    });

    test('statement: required and max 300 characters', () {
      var draft = _validDraft();
      var errors = QuestionValidator.validate(
        QuestionDraft(
          statement: '   ',
          options: draft.options,
          correctIndex: draft.correctIndex,
          explanation: draft.explanation,
          language: draft.language,
        ),
      );
      expect(errors.keys, contains(QuestionField.statement));

      draft = QuestionDraft(
        statement: 'a' * 301,
        options: draft.options,
        correctIndex: draft.correctIndex,
        explanation: draft.explanation,
        language: draft.language,
      );
      errors = QuestionValidator.validate(draft);
      expect(errors.keys, contains(QuestionField.statement));

      draft = QuestionDraft(
        statement: 'a' * 300,
        options: draft.options,
        correctIndex: draft.correctIndex,
        explanation: draft.explanation,
        language: draft.language,
      );
      expect(QuestionValidator.validate(draft), isEmpty);
    });

    test('options: exactly 4, non-empty, max 120, distinct', () {
      const base = QuestionDraft(
        statement: 'Énoncé',
        explanation: 'Explication',
        language: 'Dart',
        correctIndex: 0,
      );

      expect(
        QuestionValidator.validate(base.copyWithOptions(['a', 'b', 'c'])).keys,
        contains(QuestionField.options),
      );
      expect(
        QuestionValidator.validate(
          base.copyWithOptions(['a', 'b', 'c', 'd', 'e']),
        ).keys,
        contains(QuestionField.options),
      );
      expect(
        QuestionValidator.validate(
          base.copyWithOptions(['a', ' ', 'c', 'd']),
        ).keys,
        contains(QuestionField.options),
      );
      expect(
        QuestionValidator.validate(
          base.copyWithOptions(['a', 'a', 'c', 'd']),
        ).keys,
        contains(QuestionField.options),
      );
      expect(
        QuestionValidator.validate(
          base.copyWithOptions(['A', 'a', 'c', 'd']),
        ).keys,
        contains(QuestionField.options),
      );
      expect(
        QuestionValidator.validate(
          base.copyWithOptions(['a' * 121, 'b', 'c', 'd']),
        ).keys,
        contains(QuestionField.options),
      );
      expect(
        QuestionValidator.validate(
          base.copyWithOptions(['a' * 120, 'b', 'c', 'd']),
        ),
        isEmpty,
      );
    });

    test('correctIndex: required and between 0 and 3', () {
      final draft = _validDraft();
      for (final index in [null, -1, 4]) {
        final errors = QuestionValidator.validate(
          QuestionDraft(
            statement: draft.statement,
            options: draft.options,
            correctIndex: index,
            explanation: draft.explanation,
            language: draft.language,
          ),
        );
        expect(errors.keys, contains(QuestionField.correctIndex));
      }
      for (final index in [0, 1, 2, 3]) {
        expect(
          QuestionValidator.validate(
            QuestionDraft(
              statement: draft.statement,
              options: draft.options,
              correctIndex: index,
              explanation: draft.explanation,
              language: draft.language,
            ),
          ),
          isEmpty,
        );
      }
    });

    test('explanation: required and max 500 characters', () {
      var errors = QuestionValidator.validate(
        const QuestionDraft(
          statement: 'Énoncé',
          options: ['a', 'b', 'c', 'd'],
          correctIndex: 0,
          explanation: '  ',
          language: 'Dart',
        ),
      );
      expect(errors.keys, contains(QuestionField.explanation));

      errors = QuestionValidator.validate(
        QuestionDraft(
          statement: 'Énoncé',
          options: const ['a', 'b', 'c', 'd'],
          correctIndex: 0,
          explanation: 'a' * 501,
          language: 'Dart',
        ),
      );
      expect(errors.keys, contains(QuestionField.explanation));

      expect(
        QuestionValidator.validate(
          QuestionDraft(
            statement: 'Énoncé',
            options: const ['a', 'b', 'c', 'd'],
            correctIndex: 0,
            explanation: 'a' * 500,
            language: 'Dart',
          ),
        ),
        isEmpty,
      );
    });

    test('language: required and max 30 characters', () {
      var errors = QuestionValidator.validate(
        const QuestionDraft(
          statement: 'Énoncé',
          options: ['a', 'b', 'c', 'd'],
          correctIndex: 0,
          explanation: 'Explication',
          language: '   ',
        ),
      );
      expect(errors.keys, contains(QuestionField.language));

      errors = QuestionValidator.validate(
        QuestionDraft(
          statement: 'Énoncé',
          options: const ['a', 'b', 'c', 'd'],
          correctIndex: 0,
          explanation: 'Explication',
          language: 'a' * 31,
        ),
      );
      expect(errors.keys, contains(QuestionField.language));
    });
  });

  group('QuestionValidator.isValid', () {
    test('accepts a valid question', () {
      final question = Question(
        id: 'q1',
        statement: 'Énoncé',
        options: const ['a', 'b', 'c', 'd'],
        correctIndex: 0,
        explanation: 'Explication',
        language: 'Dart',
        level: Level.beginner,
      );
      expect(QuestionValidator.isValid(question), isTrue);
    });

    test('rejects wrong option count, bad index and blank fields', () {
      final base = Question(
        id: 'q1',
        statement: 'Énoncé',
        options: const ['a', 'b', 'c', 'd'],
        correctIndex: 0,
        explanation: 'Explication',
        language: 'Dart',
        level: Level.beginner,
      );

      expect(
        QuestionValidator.isValid(base.copyWith(options: const ['a', 'b'])),
        isFalse,
      );
      expect(
        QuestionValidator.isValid(base.copyWith(correctIndex: 4)),
        isFalse,
      );
      expect(
        QuestionValidator.isValid(base.copyWith(correctIndex: -1)),
        isFalse,
      );
      expect(QuestionValidator.isValid(base.copyWith(statement: '')), isFalse);
      expect(
        QuestionValidator.isValid(base.copyWith(explanation: '')),
        isFalse,
      );
      expect(QuestionValidator.isValid(base.copyWith(language: '')), isFalse);
      expect(
        QuestionValidator.isValid(
          base.copyWith(options: const ['a', 'a', 'b', 'c']),
        ),
        isFalse,
      );
    });
  });
}

extension on QuestionDraft {
  QuestionDraft copyWithOptions(List<String> options) {
    return QuestionDraft(
      statement: statement,
      options: options,
      correctIndex: correctIndex,
      explanation: explanation,
      language: language,
      level: level,
    );
  }
}
