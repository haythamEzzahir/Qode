import 'package:flutter_test/flutter_test.dart';
import 'package:qode/data/demo_dataset.dart';
import 'package:qode/data/technologies.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/quiz.dart';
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

      Quiz quizOf(String language, Level level) => seedQuizzes.singleWhere(
        (quiz) => quiz.language == language && quiz.level == level,
      );
      final required = [
        quizOf('Python', Level.beginner),
        quizOf('JavaScript', Level.intermediate),
        quizOf('Java', Level.beginner),
      ];
      for (final quiz in required) {
        expect(quiz.questionIds, hasLength(5), reason: quiz.title);
      }
    });

    test('every technology has one quiz of 5 questions per level', () {
      expect(seedQuizzes, hasLength(technologies.length * Level.values.length));
      for (final technology in technologies) {
        for (final level in Level.values) {
          final quiz = seedQuizzes.singleWhere(
            (quiz) => quiz.language == technology && quiz.level == level,
          );
          expect(quiz.questionIds.toSet(), hasLength(5), reason: quiz.title);
          for (final id in quiz.questionIds) {
            final question = seedQuestions.singleWhere((q) => q.id == id);
            expect(question.language, technology, reason: id);
            expect(question.level, level, reason: id);
          }
        }
      }
    });

    test('no question is asked twice in the same technology', () {
      final asked = {
        for (final question in seedQuestions)
          '${question.language} ${question.statement.toLowerCase()}',
      };
      expect(asked, hasLength(seedQuestions.length));
    });
  });
}
