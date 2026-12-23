import 'package:flutter/foundation.dart';

import '../models/quiz_attempt.dart';

/// Finished attempts, in memory only (BR-15, BR-18). Each attempt already
/// holds its own copy of the questions, so catalog edits never reach it (BR-05).
class HistoryProvider extends ChangeNotifier {
  HistoryProvider();

  final List<QuizAttempt> _attempts = [];

  /// Newest first.
  List<QuizAttempt> get attempts => List.unmodifiable(_attempts);

  int get count => _attempts.length;

  double? get averagePercent {
    if (_attempts.isEmpty) {
      return null;
    }
    final total = _attempts.fold<double>(
      0,
      (sum, attempt) => sum + attempt.percent,
    );
    return total / _attempts.length;
  }

  double? get bestPercent {
    if (_attempts.isEmpty) {
      return null;
    }
    return _attempts
        .map((attempt) => attempt.percent)
        .reduce((best, percent) => percent > best ? percent : best);
  }

  /// Distinct non-empty languages, sorted A→Z.
  List<String> get languages {
    final distinct = <String>{
      for (final attempt in _attempts)
        if (attempt.language.isNotEmpty) attempt.language,
    };
    final sorted = distinct.toList()..sort();
    return List.unmodifiable(sorted);
  }

  /// Keeps the list newest first. An attempt whose id is already saved is
  /// ignored, so a double submit never creates a duplicate (BR-14).
  void add(QuizAttempt attempt) {
    if (findById(attempt.id) != null) {
      return;
    }
    var index = 0;
    while (index < _attempts.length &&
        _attempts[index].date.isAfter(attempt.date)) {
      index++;
    }
    _attempts.insert(index, attempt);
    notifyListeners();
  }

  QuizAttempt? findById(String id) {
    for (final attempt in _attempts) {
      if (attempt.id == id) {
        return attempt;
      }
    }
    return null;
  }

  /// Last attempt of a quiz, or null when it was never played.
  QuizAttempt? latestOf(String quizId) {
    for (final attempt in attempts) {
      if (attempt.quizId == quizId) {
        return attempt;
      }
    }
    return null;
  }

  /// Null or blank language returns every attempt.
  List<QuizAttempt> filter({String? language}) {
    final wanted = language?.trim().toLowerCase() ?? '';
    if (wanted.isEmpty) {
      return attempts;
    }
    return List.unmodifiable(
      _attempts.where((attempt) => attempt.language.toLowerCase() == wanted),
    );
  }
}
