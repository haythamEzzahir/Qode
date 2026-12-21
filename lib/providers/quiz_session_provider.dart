import 'package:flutter/foundation.dart';

import '../models/question.dart';
import '../models/quiz_attempt.dart';
import '../services/scoring_service.dart';

/// Holds the quiz that the user is playing right now.
///
/// Life of a session: [start] -> [answer] / [next] / [previous] -> [submit].
/// [reset] clears everything, for example when the user leaves the quiz.
class QuizSessionProvider extends ChangeNotifier {
  QuizSessionProvider();

  String? _quizId;
  String? _quizTitle;
  List<Question> _questions = const [];

  /// One answer per question, in the same order. `null` means "not answered".
  List<int?> _answers = [];
  int _currentIndex = 0;
  bool _isActive = false;
  bool _isFinished = false;

  String? get quizId => _quizId;
  String? get quizTitle => _quizTitle;
  List<Question> get questions => List.unmodifiable(_questions);
  List<int?> get answers => List.unmodifiable(_answers);
  int get currentIndex => _currentIndex;

  /// True between [start] and [submit].
  bool get isActive => _isActive;

  /// True after [submit], until the next [start] or [reset].
  bool get isFinished => _isFinished;

  int get answeredCount => _answers.where((answer) => answer != null).length;

  /// From 0.0 (nothing answered) to 1.0 (everything answered).
  double get progress {
    if (_questions.isEmpty) {
      return 0;
    }
    return answeredCount / _questions.length;
  }

  /// Numbers shown to the user, so they start at 1 and not at 0 (BR-04).
  List<int> get unansweredNumbers {
    final numbers = <int>[];
    for (var index = 0; index < _answers.length; index++) {
      if (_answers[index] == null) {
        numbers.add(index + 1);
      }
    }
    return List.unmodifiable(numbers);
  }

  /// The quiz can be submitted only when every question has an answer (BR-04).
  bool get canSubmit =>
      _isActive && _questions.isNotEmpty && unansweredNumbers.isEmpty;

  /// Starts a new session and replaces the previous one.
  void start({
    required String quizId,
    required String quizTitle,
    required List<Question> questions,
  }) {
    if (questions.isEmpty) {
      throw ArgumentError('A quiz needs at least one question.');
    }

    _quizId = quizId;
    _quizTitle = quizTitle;
    // Copy the list: editing the catalog must not change this session (BR-05).
    _questions = List.of(questions);
    _answers = List.filled(questions.length, null);
    _currentIndex = 0;
    _isActive = true;
    _isFinished = false;
    notifyListeners();
  }

  /// Saves the chosen option (0 to 3) for the current question.
  /// A new choice replaces the old one (BR-14).
  void answer(int optionIndex) {
    if (!_isActive) {
      return;
    }
    final optionCount = _questions[_currentIndex].options.length;
    if (optionIndex < 0 || optionIndex >= optionCount) {
      return;
    }

    _answers[_currentIndex] = optionIndex;
    notifyListeners();
  }

  /// Opens the question at [index]. The index always stays inside the quiz.
  void goTo(int index) {
    if (!_isActive) {
      return;
    }
    _currentIndex = index.clamp(0, _questions.length - 1);
    notifyListeners();
  }

  void next() => goTo(_currentIndex + 1);

  void previous() => goTo(_currentIndex - 1);

  /// Ends the session and returns the finished attempt with its score.
  /// A second call throws, so one session creates only one attempt (BR-14).
  QuizAttempt submit() {
    if (!canSubmit) {
      throw StateError('The quiz cannot be submitted.');
    }

    final now = DateTime.now();
    // QuizAttempt keeps its own copy of the questions and answers (BR-05).
    final attempt = QuizAttempt(
      id: now.microsecondsSinceEpoch.toString(),
      quizId: _quizId!,
      questions: _questions,
      answers: _answers,
      date: now,
      score: ScoringService.score(_questions, _answers),
    );

    _isActive = false;
    _isFinished = true;
    notifyListeners();
    return attempt;
  }

  /// Clears the session.
  void reset() {
    _quizId = null;
    _quizTitle = null;
    _questions = const [];
    _answers = [];
    _currentIndex = 0;
    _isActive = false;
    _isFinished = false;
    notifyListeners();
  }
}
