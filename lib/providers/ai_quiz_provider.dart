import 'package:flutter/foundation.dart';

import '../models/level.dart';
import '../models/question.dart';
import '../services/ai_quiz_service.dart';

class AiQuizProvider extends ChangeNotifier {
  AiQuizProvider({required this.service});

  static const List<int> countOptions = [5, 10, 15, 20];

  final AiQuizService service;

  String? get language => null;
  Level? get level => null;
  int get count => 5;
  bool get isGenerating => false;
  String? get error => null;
  List<Question>? get generatedQuestions => null;
  bool get canGenerate => false;

  void selectLanguage(String language) {}

  void selectLevel(Level level) {}

  void setCount(int count) {}

  void cancel() {}

  void reset() {}

  Future<bool> generate() async => false;
}
