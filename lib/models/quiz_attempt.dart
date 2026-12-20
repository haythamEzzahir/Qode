import 'level.dart';
import 'question.dart';

class QuizAttempt {
  QuizAttempt({
    required this.id,
    required this.quizId,
    required List<Question> questions,
    required List<int?> answers,
    required this.date,
    required this.score,
  }) : questions = List.unmodifiable(questions),
       answers = List.unmodifiable(answers);

  final String id;
  final String quizId;
  final List<Question> questions;
  final List<int?> answers;
  final DateTime date;
  final int score;

  int get total => questions.length;

  double get percent {
    if (total == 0) {
      return 0;
    }
    return score / total * 100;
  }

  List<String> get questionIds =>
      List.unmodifiable(questions.map((question) => question.id));

  String get language => questions.isEmpty ? '' : questions.first.language;

  Level? get level => questions.isEmpty ? null : questions.first.level;
}
