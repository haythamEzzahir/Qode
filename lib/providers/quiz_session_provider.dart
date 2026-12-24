import 'package:flutter/foundation.dart';

import '../models/question.dart';
import '../models/quiz_attempt.dart';
import '../services/scoring_service.dart';

/// Gère le quiz en cours : questions, réponses et position.
///
/// Déroulement : [start] -> [answer] / [next] / [previous] -> [submit].
/// [reset] efface tout, par exemple quand l'utilisateur quitte le quiz.
class QuizSessionProvider extends ChangeNotifier {
  QuizSessionProvider();

  // État privé : modifiable uniquement par les méthodes de la classe.
  String? _quizId;
  String? _quizTitle;
  List<Question> _questions = const [];

  /// Une réponse par question, dans le même ordre. `null` = sans réponse.
  List<int?> _answers = [];
  int _currentIndex = 0;
  bool _isActive = false;
  bool _isFinished = false;

  // Accès en lecture seule pour les écrans.
  String? get quizId => _quizId;
  String? get quizTitle => _quizTitle;
  List<Question> get questions => List.unmodifiable(_questions);
  List<int?> get answers => List.unmodifiable(_answers);
  int get currentIndex => _currentIndex;

  /// Vrai entre [start] et [submit].
  bool get isActive => _isActive;

  /// Vrai après [submit], jusqu'au prochain [start] ou [reset].
  bool get isFinished => _isFinished;

  /// Nombre de questions déjà répondues.
  int get answeredCount => _answers.where((answer) => answer != null).length;

  /// Avancement, de 0.0 (aucune réponse) à 1.0 (tout est répondu).
  double get progress {
    if (_questions.isEmpty) {
      return 0;
    }
    return answeredCount / _questions.length;
  }

  /// Numéros des questions sans réponse, à partir de 1 (BR-04).
  List<int> get unansweredNumbers {
    final numbers = <int>[];
    for (var index = 0; index < _answers.length; index++) {
      if (_answers[index] == null) {
        numbers.add(index + 1);
      }
    }
    return List.unmodifiable(numbers);
  }

  /// Vrai si toutes les questions ont une réponse (BR-04).
  bool get canSubmit =>
      _isActive && _questions.isNotEmpty && unansweredNumbers.isEmpty;

  /// Démarre une nouvelle session et remplace la précédente.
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
    // Copie : modifier le catalogue ne change pas la session (BR-05).
    _questions = List.of(questions);
    _answers = List.filled(questions.length, null);
    _currentIndex = 0;
    _isActive = true;
    _isFinished = false;
    notifyListeners();
  }

  /// Enregistre l'option choisie (0 à 3) pour la question actuelle.
  /// Un nouveau choix remplace l'ancien (BR-14).
  void answer(int optionIndex) {
    if (!_isActive) {
      return;
    }
    // Ignore une option qui n'existe pas.
    final optionCount = _questions[_currentIndex].options.length;
    if (optionIndex < 0 || optionIndex >= optionCount) {
      return;
    }

    _answers[_currentIndex] = optionIndex;
    notifyListeners();
  }

  /// Ouvre la question [index], en restant toujours dans les limites du quiz.
  void goTo(int index) {
    if (!_isActive) {
      return;
    }
    _currentIndex = index.clamp(0, _questions.length - 1);
    notifyListeners();
  }

  /// Passe à la question suivante.
  void next() => goTo(_currentIndex + 1);

  /// Revient à la question précédente.
  void previous() => goTo(_currentIndex - 1);

  /// Termine la session et renvoie la tentative avec son score.
  /// Un second appel lève une erreur : une seule tentative par session (BR-14).
  QuizAttempt submit() {
    if (!canSubmit) {
      throw StateError('The quiz cannot be submitted.');
    }

    final now = DateTime.now();
    // QuizAttempt garde sa propre copie des questions et réponses (BR-05).
    final attempt = QuizAttempt(
      id: now.microsecondsSinceEpoch.toString(),
      quizId: _quizId!,
      questions: _questions,
      answers: _answers,
      date: now,
      score: ScoringService.score(_questions, _answers),
    );

    // Verrouille les réponses.
    _isActive = false;
    _isFinished = true;
    notifyListeners();
    return attempt;
  }

  /// Efface la session.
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
