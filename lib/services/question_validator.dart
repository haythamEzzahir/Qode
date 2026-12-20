import '../models/question.dart';
import '../models/question_draft.dart';

class QuestionValidator {
  static Map<QuestionField, String> validate(QuestionDraft draft) {
    final errors = <QuestionField, String>{};

    final statement = draft.statement.trim();
    if (statement.isEmpty) {
      errors[QuestionField.statement] = 'L’énoncé est obligatoire.';
    } else if (statement.length > 300) {
      errors[QuestionField.statement] =
          'L’énoncé est trop long (300 caractères max).';
    }

    if (draft.options.length != 4) {
      errors[QuestionField.options] =
          'La question doit avoir exactement 4 options.';
    } else {
      final options = draft.options.map((option) => option.trim()).toList();
      if (options.any((option) => option.isEmpty)) {
        errors[QuestionField.options] = 'Toutes les options sont obligatoires.';
      } else if (options.any((option) => option.length > 120)) {
        errors[QuestionField.options] =
            'Chaque option est limitée à 120 caractères.';
      } else if (options.map((option) => option.toLowerCase()).toSet().length !=
          4) {
        errors[QuestionField.options] = 'Les options doivent être différentes.';
      }
    }

    final correctIndex = draft.correctIndex;
    if (correctIndex == null || correctIndex < 0 || correctIndex > 3) {
      errors[QuestionField.correctIndex] =
          'Choisissez la bonne réponse (entre 0 et 3).';
    }

    final explanation = draft.explanation.trim();
    if (explanation.isEmpty) {
      errors[QuestionField.explanation] = 'L’explication est obligatoire.';
    } else if (explanation.length > 500) {
      errors[QuestionField.explanation] =
          'L’explication est trop longue (500 caractères max).';
    }

    final language = draft.language.trim();
    if (language.isEmpty) {
      errors[QuestionField.language] = 'Le langage est obligatoire.';
    } else if (language.length > 30) {
      errors[QuestionField.language] =
          'Le langage est trop long (30 caractères max).';
    }

    return errors;
  }

  static bool isValid(Question question) {
    if (question.options.length != 4) {
      return false;
    }
    if (question.correctIndex < 0 || question.correctIndex > 3) {
      return false;
    }
    return validate(QuestionDraft.fromQuestion(question)).isEmpty;
  }
}
