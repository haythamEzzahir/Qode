import 'package:flutter_test/flutter_test.dart';
import 'package:qode/data/demo_dataset.dart';
import 'package:qode/models/level.dart';
import 'package:qode/services/question_validator.dart';
import 'package:qode/services/quiz_code_generator.dart';

void main() {
  group('demo dataset (BR-19)', () {
    test('every seed question is valid and ids are unique', () {
      expect(seedQuestions, isNotEmpty);
      final ids = seedQuestions.map((question) => question.id).toSet();
      expect(ids.length, seedQuestions.length);
      for (final question in seedQuestions) {
        expect(
          QuestionValidator.isValid(question),
          isTrue,
          reason: 'Invalid seed question ${question.id}',
        );
      }
    });

    test('quiz codes are unique and valid', () {
      final codes = seedQuizzes.map((quiz) => quiz.id).toList();
      expect(codes.toSet().length, codes.length);
      for (final code in codes) {
        expect(code.length, QuizCodeGenerator.length);
        for (final rune in code.runes) {
          expect(
            QuizCodeGenerator.alphabet.contains(String.fromCharCode(rune)),
            isTrue,
            reason: 'Invalid character in code $code',
          );
        }
      }
    });

    test('every quiz links only existing questions', () {
      final questionIds = seedQuestions.map((question) => question.id).toSet();
      for (final quiz in seedQuizzes) {
        expect(quiz.questionIds, isNotEmpty);
        for (final questionId in quiz.questionIds) {
          expect(
            questionIds.contains(questionId),
            isTrue,
            reason: 'Missing question $questionId in quiz ${quiz.id}',
          );
        }
      }
    });

    test('contains the required scenarios with 5 questions each', () {
      final dart = seedQuizzes.singleWhere((quiz) => quiz.id == 'DART26');
      expect(dart.language, 'Dart');
      expect(dart.level, Level.beginner);
      expect(dart.questionIds, hasLength(5));

      final python = seedQuizzes.singleWhere(
        (quiz) => quiz.language == 'Python',
      );
      expect(python.level, Level.beginner);
      expect(python.questionIds, hasLength(5));

      final js = seedQuizzes.singleWhere(
        (quiz) => quiz.language == 'JavaScript',
      );
      expect(js.level, Level.intermediate);
      expect(js.questionIds, hasLength(5));

      final java = seedQuizzes.singleWhere((quiz) => quiz.language == 'Java');
      expect(java.level, Level.beginner);
      expect(java.questionIds, hasLength(5));
    });
  });
}
