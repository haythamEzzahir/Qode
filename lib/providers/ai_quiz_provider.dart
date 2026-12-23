import 'package:flutter/foundation.dart';

import '../models/level.dart';
import '../models/question.dart';
import '../services/ai_quiz_service.dart';

/// Holds the AI quiz choices (prompt, language, level, count) and the
/// generation state.
class AiQuizProvider extends ChangeNotifier {
  AiQuizProvider({required AiQuizService service}) : _service = service;

  static const List<int> countOptions = [5, 10, 15, 20];

  final AiQuizService _service;

  String _prompt = '';
  String? _language;
  Level? _level;
  int _count = countOptions.first;
  bool _isGenerating = false;
  String? _error;
  List<Question>? _generatedQuestions;
  String? _generatedTitle;
  AiClarification? _clarification;

  /// The answers already given to the AI for the current request.
  final List<AiAnswer> _answers = [];

  /// Number of the latest request. [cancel], [reset] and a new [generate]
  /// increase it, so an older response can be recognised and ignored.
  int _requestNumber = 0;

  /// What the user wants in the quiz, in their own words.
  String get prompt => _prompt;

  /// Optional when there is a prompt.
  String? get language => _language;
  Level? get level => _level;
  int get count => _count;
  bool get isGenerating => _isGenerating;

  /// French message to show to the user, or null when there is no error.
  String? get error => _error;

  /// The questions of the last success, or null.
  List<Question>? get generatedQuestions => _generatedQuestions;

  /// Title written by the AI for the last success, or null.
  String? get generatedTitle => _generatedTitle;

  /// Question the AI asks because the prompt is unclear, or null.
  AiClarification? get clarification => _clarification;

  bool get canGenerate =>
      (_language != null || _prompt.trim().isNotEmpty) &&
      _level != null &&
      countOptions.contains(_count) &&
      !_isGenerating;

  void setPrompt(String prompt) {
    _prompt = prompt;
    notifyListeners();
  }

  /// Choosing a language starts a new AI quiz, so the old result is removed.
  /// Null removes the choice.
  void selectLanguage(String? language) {
    _language = language;
    _error = null;
    _generatedQuestions = null;
    _generatedTitle = null;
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
    _clarification = null;
    _answers.clear();
    _isGenerating = false;
    _generatedQuestions = null;
    _generatedTitle = null;
    notifyListeners();
  }

  /// Goes back to the initial state.
  void reset() {
    _requestNumber++;
    _clarification = null;
    _answers.clear();
    _prompt = '';
    _language = null;
    _level = null;
    _count = countOptions.first;
    _isGenerating = false;
    _error = null;
    _generatedQuestions = null;
    _generatedTitle = null;
    notifyListeners();
  }

  /// Answers the [clarification], then asks for the questions again.
  Future<bool> answer(String text) async {
    final question = _clarification?.question;
    final answer = text.trim();
    if (question == null || answer.isEmpty) {
      return false;
    }
    _answers.add((question: question, answer: answer));
    return generate();
  }

  /// Asks the AI service for questions. Returns true only on success: when it
  /// is false, look at [error] and [clarification].
  Future<bool> generate() async {
    if (!canGenerate) {
      return false;
    }

    _requestNumber++;
    final requestNumber = _requestNumber;
    _isGenerating = true;
    _error = null;
    _clarification = null;
    _generatedQuestions = null;
    _generatedTitle = null;
    notifyListeners();

    AiQuizResult? result;
    String? error;
    AiClarification? clarification;
    try {
      result = await _service.generate(
        prompt: _prompt,
        answers: List.of(_answers),
        language: _language,
        level: _level!,
        count: _count,
      );
    } on AiClarification catch (question) {
      clarification = question;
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
    _clarification = clarification;
    if (result != null) {
      _generatedQuestions = result.questions;
      _generatedTitle = result.title;
    }
    notifyListeners();
    return result != null;
  }

  @override
  void dispose() {
    // A response arriving after dispose must not call notifyListeners().
    _requestNumber++;
    super.dispose();
  }
}
