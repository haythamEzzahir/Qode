import 'package:flutter/foundation.dart';

import '../models/level.dart';
import '../models/question.dart';
import '../services/ai_quiz_service.dart';

/// Holds the AI quiz choices (language, level, count) and the generation state.
class AiQuizProvider extends ChangeNotifier {
  AiQuizProvider({required AiQuizService service}) : _service = service;

  static const List<int> countOptions = [5, 10, 15, 20];

  final AiQuizService _service;

  String? _language;
  Level? _level;
  int _count = countOptions.first;
  bool _isGenerating = false;
  String? _error;
  List<Question>? _generatedQuestions;

  /// Number of the latest request. [cancel], [reset] and a new [generate]
  /// increase it, so an older response can be recognised and ignored.
  int _requestNumber = 0;

  String? get language => _language;
  Level? get level => _level;
  int get count => _count;
  bool get isGenerating => _isGenerating;

  /// French message to show to the user, or null when there is no error.
  String? get error => _error;

  /// The questions of the last success, or null.
  List<Question>? get generatedQuestions => _generatedQuestions;

  bool get canGenerate =>
      _language != null &&
      _level != null &&
      countOptions.contains(_count) &&
      !_isGenerating;

  /// Choosing a language starts a new AI quiz, so the old result is removed.
  void selectLanguage(String language) {
    _language = language;
    _error = null;
    _generatedQuestions = null;
    notifyListeners();
  }

  void selectLevel(Level level) {
    _level = level;
    notifyListeners();
  }

  /// Only the values of [countOptions] are accepted (BR-13).
  void setCount(int count) {
    if (!countOptions.contains(count)) {
      return;
    }
    _count = count;
    notifyListeners();
  }

  /// Stops waiting for the response. If it arrives later, it is ignored.
  void cancel() {
    _requestNumber++;
    _isGenerating = false;
    _generatedQuestions = null;
    notifyListeners();
  }

  /// Goes back to the initial state.
  void reset() {
    _requestNumber++;
    _language = null;
    _level = null;
    _count = countOptions.first;
    _isGenerating = false;
    _error = null;
    _generatedQuestions = null;
    notifyListeners();
  }

  /// Asks the AI service for questions. Returns true only on success.
  Future<bool> generate() async {
    if (!canGenerate) {
      return false;
    }

    _requestNumber++;
    final requestNumber = _requestNumber;
    _isGenerating = true;
    _error = null;
    _generatedQuestions = null;
    notifyListeners();

    List<Question>? questions;
    String? error;
    try {
      questions = await _service.generate(
        language: _language!,
        level: _level!,
        count: _count,
      );
    } on AiQuizException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Une erreur inattendue est survenue. Réessayez.';
    }

    // The user cancelled or started a new request while we were waiting.
    if (requestNumber != _requestNumber) {
      return false;
    }

    _isGenerating = false;
    _error = error;
    if (questions != null) {
      _generatedQuestions = List.unmodifiable(questions);
    }
    notifyListeners();
    return error == null;
  }

  @override
  void dispose() {
    // A response arriving after dispose must not call notifyListeners().
    _requestNumber++;
    super.dispose();
  }
}
