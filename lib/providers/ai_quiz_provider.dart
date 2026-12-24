import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../models/level.dart';
import '../models/question.dart';
import '../services/ai_quiz_service.dart';
import '../services/fit_texts.dart';

/// Gère les choix du quiz IA (demande, langage, niveau, nombre) et l'état de
/// la génération.
class AiQuizProvider extends ChangeNotifier {
  AiQuizProvider({required AiQuizService service}) : _service = service;

  /// Nombres de questions autorisés (BR-13).
  static const List<int> countOptions = [5, 10, 15, 20];

  final AiQuizService _service;

  // Choix de l'utilisateur et état de la demande.
  String _prompt = '';
  String? _language;

  /// Titre du quiz et textes des parties choisies, pour un quiz de cours.
  String? _courseQuizTitle;
  List<CourseExcerpt> _courseParts = const [];
  Level? _level;
  int _count = countOptions.first;
  bool _isGenerating = false;
  String? _error;
  List<Question>? _generatedQuestions;
  String? _generatedTitle;
  AiClarification? _clarification;

  /// Réponses déjà données à l'IA pour la demande en cours.
  final List<AiAnswer> _answers = [];

  /// Numéro de la dernière demande. [cancel], [reset] et [generate]
  /// l'augmentent, ce qui permet d'ignorer une ancienne réponse.
  int _requestNumber = 0;

  /// Description du quiz, écrite par l'utilisateur.
  String get prompt => _prompt;

  /// Langage choisi, facultatif s'il y a une description.
  String? get language => _language;
  Level? get level => _level;
  int get count => _count;
  bool get isGenerating => _isGenerating;

  /// Message d'erreur à afficher, ou null s'il n'y a pas d'erreur.
  String? get error => _error;

  /// Questions de la dernière génération réussie, ou null.
  List<Question>? get generatedQuestions => _generatedQuestions;

  /// Titre de la dernière génération réussie, ou null s'il n'y en a pas.
  String? get generatedTitle => _generatedTitle;

  /// Question posée par l'IA si la demande n'est pas claire, ou null.
  AiClarification? get clarification => _clarification;

  /// Il faut un langage ou une description, un niveau, un nombre autorisé et
  /// aucune génération en cours.
  bool get canGenerate =>
      (_language != null || _prompt.trim().isNotEmpty) &&
      _level != null &&
      countOptions.contains(_count) &&
      !_isGenerating;

  /// Enregistre la description du quiz.
  void setPrompt(String prompt) {
    _prompt = prompt;
    notifyListeners();
  }

  /// Choisit le langage et efface l'ancien résultat.
  /// Null retire le choix.
  void selectLanguage(String? language) {
    _language = language;
    _error = null;
    _generatedQuestions = null;
    _generatedTitle = null;
    notifyListeners();
  }

  /// Prépare un quiz sur les parties choisies ([parts]) d'un cours.
  /// Sans partie, il n'y a rien à générer.
  void selectCourseParts(Course course, List<CoursePart> parts) {
    // Titre selon le nombre de parties choisies.
    _courseQuizTitle = switch (parts.length) {
      0 => null,
      1 => parts.single.title,
      final count when count == course.parts.length => course.title,
      2 => '${parts.first.title} + 1 partie',
      final count => '${parts.first.title} + ${count - 1} parties',
    };
    // Adapte les textes à la longueur maximale acceptée par le service.
    final pages = [for (final part in parts) course.pagesOf(part)];
    final texts = fitTexts(
      [for (final partPages in pages) ...partPages],
      // Réserve un caractère par page pour le retour à la ligne.
      AiQuizService.maxCourseTextLength - pages.expand((p) => p).length,
    );
    // Regroupe les pages par partie et retire les parties vides.
    var start = 0;
    _courseParts =
        [
          for (final (index, part) in parts.indexed)
            (
              title: part.title,
              text: texts
                  .sublist(start, start += pages[index].length)
                  .join('\n'),
            ),
        ].where((part) => part.text.trim().isNotEmpty).toList();
    selectLanguage(parts.isEmpty ? null : course.subject);
  }

  /// Enregistre le niveau choisi.
  void selectLevel(Level level) {
    _level = level;
    notifyListeners();
  }

  /// Accepte uniquement les valeurs de [countOptions] (BR-13).
  void setCount(int count) {
    if (!countOptions.contains(count)) {
      return;
    }
    _count = count;
    notifyListeners();
  }

  /// Annule l'attente. Une réponse reçue plus tard sera ignorée.
  void cancel() {
    _requestNumber++;
    _clarification = null;
    _answers.clear();
    _isGenerating = false;
    _generatedQuestions = null;
    _generatedTitle = null;
    notifyListeners();
  }

  /// Revient à l'état initial.
  void reset() {
    _requestNumber++;
    _clarification = null;
    _answers.clear();
    _prompt = '';
    _language = null;
    _courseQuizTitle = null;
    _courseParts = const [];
    _level = null;
    _count = countOptions.first;
    _isGenerating = false;
    _error = null;
    _generatedQuestions = null;
    _generatedTitle = null;
    notifyListeners();
  }

  /// Répond à la [clarification], puis relance la génération.
  Future<bool> answer(String text) async {
    final question = _clarification?.question;
    final answer = text.trim();
    if (question == null || answer.isEmpty) {
      return false;
    }
    _answers.add((question: question, answer: answer));
    return generate();
  }

  /// Demande les questions au service IA. Renvoie true seulement en cas de
  /// succès ; sinon, voir [error] et [clarification].
  Future<bool> generate() async {
    if (!canGenerate) {
      return false;
    }

    // Nouvelle demande : numéro unique et effacement de l'ancien résultat.
    _requestNumber++;
    final requestNumber = _requestNumber;
    _isGenerating = true;
    _error = null;
    _clarification = null;
    _generatedQuestions = null;
    _generatedTitle = null;
    notifyListeners();

    // Appel du service : questions, demande de précision ou erreur.
    AiQuizResult? result;
    String? error;
    AiClarification? clarification;
    try {
      result = await _service.generate(
        prompt: _prompt,
        answers: List.of(_answers),
        courseParts: _courseParts,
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

    // Demande annulée ou remplacée pendant l'attente : réponse ignorée.
    if (requestNumber != _requestNumber) {
      return false;
    }

    // Enregistre le résultat et prévient l'écran.
    _isGenerating = false;
    _error = error;
    _clarification = clarification;
    if (result != null) {
      _generatedQuestions = result.questions;
      _generatedTitle = _courseQuizTitle ?? result.title;
    }
    notifyListeners();
    return result != null;
  }

  @override
  void dispose() {
    // Une réponse reçue après dispose ne doit pas appeler notifyListeners().
    _requestNumber++;
    super.dispose();
  }
}
