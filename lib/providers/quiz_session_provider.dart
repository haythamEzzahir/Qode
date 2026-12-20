import 'package:flutter/foundation.dart';

import '../models/question.dart';
import '../models/quiz_attempt.dart';

class QuizSessionProvider extends ChangeNotifier {
  QuizSessionProvider();

  String? get quizId => null;
  String? get quizTitle => null;
  List<Question> get questions => const [];
  List<int?> get answers => const [];
  int get currentIndex => 0;
  bool get isActive => false;
  bool get isFinished => false;
  int get answeredCount => 0;
  double get progress => 0;
  List<int> get unansweredNumbers => const [];
  bool get canSubmit => false;

  void start({
    required String quizId,
    required String quizTitle,
    required List<Question> questions,
  }) {}

  void answer(int optionIndex) {}

  void goTo(int index) {}

  void next() {}

  void previous() {}

  QuizAttempt submit() => throw StateError('No active quiz session');

  void reset() {}
}
