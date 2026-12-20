import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/services/scoring_service.dart';

Question _question({required int correctIndex}) {
  return Question(
    id: 'q',
    statement: 'Énoncé',
    options: const ['A', 'B', 'C', 'D'],
    correctIndex: correctIndex,
    explanation: 'Explication',
    language: 'Dart',
    level: Level.beginner,
  );
}

void main() {
  group('ScoringService.isCorrect', () {
    test('matches the correct index only', () {
      final question = _question(correctIndex: 2);
      expect(ScoringService.isCorrect(question, 2), isTrue);
      expect(ScoringService.isCorrect(question, 1), isFalse);
      expect(ScoringService.isCorrect(question, null), isFalse);
      expect(ScoringService.isCorrect(question, 4), isFalse);
      expect(ScoringService.isCorrect(question, -1), isFalse);
    });
  });

  group('ScoringService.score (BR-03, BR-06)', () {
    test('4 correct out of 5 scores 4 (80 %)', () {
      final questions = List.generate(5, (_) => _question(correctIndex: 1));
      final score = ScoringService.score(questions, const [1, 1, 1, 1, 0]);
      expect(score, 4);
      expect(ScoringService.percent(score, questions.length), 80.0);
    });

    test('all correct', () {
      final questions = List.generate(3, (_) => _question(correctIndex: 0));
      expect(ScoringService.score(questions, const [0, 0, 0]), 3);
      expect(ScoringService.percent(3, 3), 100.0);
    });

    test('all wrong or missing', () {
      final questions = List.generate(3, (_) => _question(correctIndex: 2));
      expect(ScoringService.score(questions, const [0, 1, null]), 0);
      expect(ScoringService.score(questions, const []), 0);
      expect(ScoringService.percent(0, 3), 0.0);
    });

    test('empty question list', () {
      expect(ScoringService.score(const [], const []), 0);
      expect(ScoringService.percent(0, 0), 0);
    });

    test('out-of-range or missing answers never score', () {
      final questions = [
        _question(correctIndex: 0),
        _question(correctIndex: 3),
      ];
      expect(ScoringService.score(questions, const [4, null]), 0);
      expect(ScoringService.score(questions, const [0]), 1);
      expect(ScoringService.percent(1, 2), 50.0);
    });

    test('percent with non-positive total returns 0', () {
      expect(ScoringService.percent(3, 0), 0);
      expect(ScoringService.percent(3, -1), 0);
    });
  });
}
