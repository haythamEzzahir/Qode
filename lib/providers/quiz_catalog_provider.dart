import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/content_source.dart';
import '../models/level.dart';
import '../models/question.dart';
import '../models/question_draft.dart';
import '../models/quiz.dart';
import '../services/question_validator.dart';
import '../services/quiz_code_generator.dart';

enum QuizField { title, language, level }

class QuizCatalogProvider extends ChangeNotifier {
  QuizCatalogProvider({
    List<Question> seedQuestions = const [],
    List<Quiz> seedQuizzes = const [],
  }) : _questions = List.of(seedQuestions),
       _quizzes = _sortNewestFirst(seedQuizzes),
       _builtInIds = {for (final quiz in seedQuizzes) quiz.id};

  final List<Question> _questions;
  final List<Quiz> _quizzes;
  final Set<String> _builtInIds;
  final Random _random = Random();
  int _questionSequence = 0;

  List<Question> get questions => List.unmodifiable(_questions);

  List<Quiz> get quizzes => List.unmodifiable(_quizzes);

  List<Quiz> get aiQuizzes => List.unmodifiable(
    _quizzes.where((quiz) => quiz.source == ContentSource.ai),
  );

  /// Quizzes made by the user, by hand or with AI, newest first.
  List<Quiz> get personalQuizzes => List.unmodifiable(
    _quizzes.where((quiz) => !_builtInIds.contains(quiz.id)),
  );

  /// Quizzes shipped with the app for [language], easiest first.
  List<Quiz> builtInQuizzesOf(String language) {
    final result = [
      for (final quiz in _quizzes)
        if (_builtInIds.contains(quiz.id) && quiz.language == language) quiz,
    ]..sort((a, b) => a.level.index.compareTo(b.level.index));
    return List.unmodifiable(result);
  }

  List<String> get languages {
    final distinct = <String>{
      for (final question in _questions)
        if (question.language.isNotEmpty) question.language,
    };
    final sorted = distinct.toList()..sort();
    return List.unmodifiable(sorted);
  }

  Quiz? get featuredQuiz {
    for (final quiz in _quizzes) {
      if (quiz.source == ContentSource.manual && _hasExistingQuestion(quiz)) {
        return quiz;
      }
    }
    for (final quiz in _quizzes) {
      if (_hasExistingQuestion(quiz)) {
        return quiz;
      }
    }
    return null;
  }

  int questionCountOf(String quizId) {
    final quiz = _findQuiz(quizId);
    if (quiz == null) {
      return 0;
    }
    return quiz.questionIds.where((id) => findQuestionById(id) != null).length;
  }

  List<Question> questionsOfQuiz(String quizId) {
    final quiz = _findQuiz(quizId);
    if (quiz == null) {
      return const [];
    }
    final result = <Question>[];
    for (final questionId in quiz.questionIds) {
      final question = findQuestionById(questionId);
      if (question != null) {
        result.add(question);
      }
    }
    return List.unmodifiable(result);
  }

  Question? findQuestionById(String id) {
    for (final question in _questions) {
      if (question.id == id) {
        return question;
      }
    }
    return null;
  }

  Quiz? findByCode(String code) {
    final normalized = QuizCodeGenerator.normalize(code);
    if (normalized.isEmpty) {
      return null;
    }
    return _findQuiz(normalized);
  }

  List<Question> filterQuestions({
    String? language,
    Level? level,
    String? quizId,
  }) {
    Set<String>? allowedIds;
    if (quizId != null) {
      allowedIds =
          questionsOfQuiz(quizId).map((question) => question.id).toSet();
    }
    final result = <Question>[
      for (final question in _questions)
        if ((language == null ||
                language.isEmpty ||
                question.language == language) &&
            (level == null || question.level == level) &&
            (allowedIds == null || allowedIds.contains(question.id)))
          question,
    ];
    return List.unmodifiable(result);
  }

  ({Quiz? quiz, Map<QuizField, String> errors}) addQuiz({
    required String title,
    required String language,
    Level? level,
    ContentSource source = ContentSource.manual,
  }) {
    final errors = <QuizField, String>{};

    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      errors[QuizField.title] = 'Le titre est obligatoire.';
    } else if (trimmedTitle.length > 100) {
      errors[QuizField.title] = 'Le titre est trop long (100 caractères max).';
    }

    final trimmedLanguage = language.trim();
    if (trimmedLanguage.isEmpty) {
      errors[QuizField.language] = 'Le langage est obligatoire.';
    } else if (trimmedLanguage.length > 30) {
      errors[QuizField.language] =
          'Le langage est trop long (30 caractères max).';
    }

    if (level == null) {
      errors[QuizField.level] = 'Le niveau est obligatoire.';
    }

    if (errors.isNotEmpty) {
      return (quiz: null, errors: errors);
    }

    final code = _generateUniqueCode();
    final quiz = Quiz(
      id: code,
      title: trimmedTitle,
      language: _canonicalLanguage(trimmedLanguage),
      level: level!,
      questionIds: const [],
      source: source,
      createdAt: DateTime.now(),
    );
    _quizzes.insert(0, quiz);
    notifyListeners();
    return (quiz: quiz, errors: <QuizField, String>{});
  }

  Map<QuestionField, String> addQuestion(String quizId, QuestionDraft draft) {
    final quizIndex = _quizzes.indexWhere((quiz) => quiz.id == quizId);
    if (quizIndex == -1) {
      throw StateError('Unknown quiz: $quizId');
    }

    final errors = QuestionValidator.validate(draft);
    if (errors.isNotEmpty) {
      return errors;
    }

    final question = _buildQuestion(id: _newQuestionId(), draft: draft);
    _questions.add(question);
    final quiz = _quizzes[quizIndex];
    _quizzes[quizIndex] = quiz.copyWith(
      questionIds: [...quiz.questionIds, question.id],
    );
    notifyListeners();
    return <QuestionField, String>{};
  }

  Map<QuestionField, String> updateQuestion(
    String questionId,
    QuestionDraft draft,
  ) {
    final index = _questions.indexWhere(
      (question) => question.id == questionId,
    );
    if (index == -1) {
      throw StateError('Unknown question: $questionId');
    }

    final errors = QuestionValidator.validate(draft);
    if (errors.isNotEmpty) {
      return errors;
    }

    final existing = _questions[index];
    _questions[index] = _buildQuestion(
      id: existing.id,
      draft: draft,
      source: existing.source,
    );
    notifyListeners();
    return <QuestionField, String>{};
  }

  bool removeQuestion(String quizId, String questionId) {
    final quizIndex = _quizzes.indexWhere((quiz) => quiz.id == quizId);
    if (quizIndex == -1) {
      return false;
    }
    final quiz = _quizzes[quizIndex];
    if (!quiz.questionIds.contains(questionId)) {
      return false;
    }

    _quizzes[quizIndex] = quiz.copyWith(
      questionIds: quiz.questionIds
          .where((id) => id != questionId)
          .toList(growable: false),
    );
    final stillReferenced = _quizzes.any(
      (item) => item.questionIds.contains(questionId),
    );
    if (!stillReferenced) {
      _questions.removeWhere((question) => question.id == questionId);
    }
    notifyListeners();
    return true;
  }

  /// Without a [title], the quiz is named after its language and level.
  Quiz addAiQuiz({
    required String language,
    required Level level,
    required List<Question> questions,
    String? title,
  }) {
    final trimmedLanguage = language.trim();
    if (trimmedLanguage.isEmpty || questions.isEmpty) {
      throw ArgumentError('Language and questions are required.');
    }
    for (final question in questions) {
      if (!QuestionValidator.isValid(question)) {
        throw ArgumentError('Invalid question: ${question.id}');
      }
    }

    final canonicalLanguage = _canonicalLanguage(trimmedLanguage);
    final storedIds = <String>[];
    for (final question in questions) {
      final questionId =
          findQuestionById(question.id) == null
              ? question.id
              : _newQuestionId();
      final stored = question.copyWith(
        id: questionId,
        language: canonicalLanguage,
        source: ContentSource.ai,
      );
      _questions.add(stored);
      storedIds.add(stored.id);
    }

    final quiz = Quiz(
      id: _generateUniqueCode(),
      title: title ?? 'Quiz IA – $canonicalLanguage (${level.label})',
      language: canonicalLanguage,
      level: level,
      questionIds: storedIds,
      source: ContentSource.ai,
      createdAt: DateTime.now(),
    );
    _quizzes.insert(0, quiz);
    notifyListeners();
    return quiz;
  }

  Quiz? _findQuiz(String quizId) {
    for (final quiz in _quizzes) {
      if (quiz.id == quizId) {
        return quiz;
      }
    }
    return null;
  }

  bool _hasExistingQuestion(Quiz quiz) {
    return quiz.questionIds.any(
      (questionId) => _questions.any((question) => question.id == questionId),
    );
  }

  String _canonicalLanguage(String input) {
    final lower = input.toLowerCase();
    for (final question in _questions) {
      if (question.language.toLowerCase() == lower) {
        return question.language;
      }
    }
    for (final quiz in _quizzes) {
      if (quiz.language.toLowerCase() == lower) {
        return quiz.language;
      }
    }
    return input;
  }

  String _newQuestionId() {
    _questionSequence += 1;
    return 'q-${DateTime.now().microsecondsSinceEpoch}-$_questionSequence';
  }

  String _generateUniqueCode() {
    for (var attempt = 0; attempt < 1000; attempt++) {
      final code = QuizCodeGenerator.generate(random: _random);
      if (!_quizzes.any((quiz) => quiz.id == code)) {
        return code;
      }
    }
    throw StateError('Unable to generate a unique quiz code.');
  }

  Question _buildQuestion({
    required String id,
    required QuestionDraft draft,
    ContentSource source = ContentSource.manual,
  }) {
    return Question(
      id: id,
      statement: draft.statement.trim(),
      options: draft.options.map((option) => option.trim()).toList(),
      correctIndex: draft.correctIndex!,
      explanation: draft.explanation.trim(),
      language: _canonicalLanguage(draft.language.trim()),
      level: draft.level,
      source: source,
    );
  }

  static List<Quiz> _sortNewestFirst(Iterable<Quiz> quizzes) {
    final list = List<Quiz>.of(quizzes);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }
}
