import '../models/question.dart';

class ScoringService {
  static bool isCorrect(Question question, int? answer) {
    return answer == question.correctIndex;
  }

  static int score(List<Question> questions, List<int?> answers) {
    var total = 0;
    for (var index = 0; index < questions.length; index++) {
      final answer = index < answers.length ? answers[index] : null;
      if (isCorrect(questions[index], answer)) {
        total += 1;
      }
    }
    return total;
  }

  static double percent(int score, int total) {
    if (total <= 0) {
      return 0;
    }
    return score / total * 100;
  }
}
