import 'package:flutter/foundation.dart';

import '../models/quiz_attempt.dart';

class HistoryProvider extends ChangeNotifier {
  HistoryProvider();

  List<QuizAttempt> get attempts => const [];
  int get count => 0;
  double? get averagePercent => null;
  double? get bestPercent => null;
  List<String> get languages => const [];

  void add(QuizAttempt attempt) {}

  QuizAttempt? findById(String id) => null;

  List<QuizAttempt> filter({String? language}) => const [];
}
