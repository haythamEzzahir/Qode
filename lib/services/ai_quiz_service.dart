import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/content_source.dart';
import '../models/level.dart';
import '../models/question.dart';
import 'question_validator.dart';

class AiQuizException implements Exception {
  const AiQuizException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The request is unclear: the user must answer [question] first.
class AiClarification implements Exception {
  const AiClarification(this.question, [this.suggestions = const []]);

  final String question;

  /// Short possible answers. Can be empty.
  final List<String> suggestions;
}

/// One part of a course: its title and its text.
typedef CourseExcerpt = ({String title, String text});

/// A question of the AI and the user's answer.
typedef AiAnswer = ({String question, String answer});

/// What the AI returns. [title] is null when the AI did not write one.
class AiQuizResult {
  AiQuizResult({required List<Question> questions, this.title})
    : questions = List.unmodifiable(questions);

  final String? title;
  final List<Question> questions;
}

class AiQuizService {
  AiQuizService({
    required this.baseUrl,
    this.client,
    this.timeout = const Duration(seconds: 60),
  });

  static const List<int> allowedCounts = [5, 10, 15, 20];
  static const int maxPromptLength = 500;
  static const int maxAnswerLength = 300;

  /// For the text of all the course parts together.
  static const int maxCourseTextLength = 60000;

  /// Language of a prompt for which the AI did not name a technology.
  static const String defaultLanguage = 'Programmation';

  final Uri baseUrl;
  final http.Client? client;
  final Duration timeout;

  /// Needs a [language], a [prompt] in the user's own words, or both.
  ///
  /// With [courseParts], the quiz is about this course only.
  ///
  /// Throws an [AiClarification] when the AI needs an answer first. Then call
  /// it again with the answer added to [answers].
  Future<AiQuizResult> generate({
    required Level level,
    required int count,
    String? language,
    String prompt = '',
    List<AiAnswer> answers = const [],
    List<CourseExcerpt> courseParts = const [],
  }) async {
    final trimmedLanguage = language?.trim() ?? '';
    final trimmedPrompt = prompt.trim();
    if (trimmedLanguage.isEmpty && trimmedPrompt.isEmpty) {
      throw const AiQuizException(
        'Décrivez votre quiz ou choisissez un langage.',
      );
    }
    if (trimmedPrompt.length > maxPromptLength) {
      throw const AiQuizException(
        'La demande est trop longue ($maxPromptLength caractères max).',
      );
    }
    if (trimmedLanguage.length > 30) {
      throw const AiQuizException(
        'Le langage est trop long (30 caractères max).',
      );
    }
    if (!allowedCounts.contains(count)) {
      throw const AiQuizException('Le nombre de questions est invalide.');
    }

    final ownsClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .post(
            _generateUri(),
            headers: <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(<String, dynamic>{
              if (trimmedLanguage.isNotEmpty) 'language': trimmedLanguage,
              if (trimmedPrompt.isNotEmpty) 'prompt': trimmedPrompt,
              if (answers.isNotEmpty)
                'clarifications': [
                  for (final (:question, :answer) in answers)
                    {'question': question, 'answer': answer.trim()},
                ],
              if (courseParts.isNotEmpty)
                'courseParts': [
                  for (final (:title, :text) in courseParts)
                    {'title': title, 'text': text},
                ],
              'level': level.apiValue,
              'count': count,
            }),
          )
          .timeout(timeout);

      if (response.statusCode != 200) {
        throw AiQuizException(_errorMessage(response));
      }

      return _parse(
        response.body,
        count: count,
        language: trimmedLanguage,
        level: level,
      );
    } on AiQuizException {
      rethrow;
    } on AiClarification {
      rethrow;
    } on TimeoutException {
      throw const AiQuizException('La génération IA a expiré. Réessayez.');
    } on FormatException {
      throw const AiQuizException('La réponse du serveur IA est invalide.');
    } catch (_) {
      throw const AiQuizException('Impossible de contacter le serveur IA.');
    } finally {
      if (ownsClient) httpClient.close();
    }
  }

  Uri _generateUri() {
    final basePath =
        baseUrl.path.endsWith('/')
            ? baseUrl.path.substring(0, baseUrl.path.length - 1)
            : baseUrl.path;
    return baseUrl.replace(path: '$basePath/api/generate');
  }

  AiQuizResult _parse(
    String body, {
    required int count,
    required String language,
    required Level level,
  }) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid AI response');
    }
    if (decoded['clarification'] case final Map<String, dynamic> json) {
      final question = _text(json['question'], 300);
      if (question == null) {
        throw const FormatException('Invalid clarification');
      }
      throw AiClarification(question, [
        if (json['suggestions'] case final List<dynamic> suggestions)
          for (final suggestion in suggestions)
            if (_text(suggestion, 80) case final text?) text,
      ]);
    }
    final rawQuestions = decoded['questions'];
    if (rawQuestions is! List || rawQuestions.length != count) {
      throw const AiQuizException(
        'Le serveur IA a renvoyé un nombre de questions incorrect.',
      );
    }

    final quizLanguage =
        language.isNotEmpty
            ? language
            : _text(decoded['language'], 30) ?? defaultLanguage;
    final prefix = DateTime.now().microsecondsSinceEpoch;
    final questions = <Question>[];
    for (var index = 0; index < rawQuestions.length; index++) {
      final item = rawQuestions[index];
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid AI question');
      }
      final question = Question.fromJson(
        item,
        id: 'ai-$prefix-$index',
        language: quizLanguage,
        level: level,
        source: ContentSource.ai,
      );
      if (!QuestionValidator.isValid(question)) {
        throw const AiQuizException('Une question générée est invalide.');
      }
      questions.add(question);
    }
    return AiQuizResult(
      questions: questions,
      title: _text(decoded['title'], 100),
    );
  }

  static String? _text(Object? value, int maxLength) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty || text.length > maxLength ? null : text;
  }

  String _errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['error'];
        if (message is String && message.trim().isNotEmpty) return message;
      }
    } on FormatException {
      return _fallbackError(response.statusCode);
    }
    return _fallbackError(response.statusCode);
  }

  String _fallbackError(int statusCode) {
    if (statusCode >= 500) {
      return 'Le service IA est indisponible.';
    }
    return 'Le service IA a refusé la demande.';
  }
}
