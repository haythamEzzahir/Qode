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

class AiQuizService {
  AiQuizService({
    required this.baseUrl,
    this.client,
    this.timeout = const Duration(seconds: 60),
  });

  static const List<int> allowedCounts = [5, 10, 15, 20];

  final Uri baseUrl;
  final http.Client? client;
  final Duration timeout;

  Future<List<Question>> generate({
    required String language,
    required Level level,
    required int count,
  }) async {
    final trimmedLanguage = language.trim();
    if (trimmedLanguage.isEmpty) {
      throw const AiQuizException('Le langage est obligatoire.');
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
              'language': trimmedLanguage,
              'level': level.apiValue,
              'count': count,
            }),
          )
          .timeout(timeout);

      if (response.statusCode != 200) {
        throw AiQuizException(_errorMessage(response));
      }

      return _parseQuestions(
        response.body,
        count: count,
        language: trimmedLanguage,
        level: level,
      );
    } on AiQuizException {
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

  List<Question> _parseQuestions(
    String body, {
    required int count,
    required String language,
    required Level level,
  }) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid AI response');
    }
    final rawQuestions = decoded['questions'];
    if (rawQuestions is! List || rawQuestions.length != count) {
      throw const AiQuizException(
        'Le serveur IA a renvoyé un nombre de questions incorrect.',
      );
    }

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
        language: language,
        level: level,
        source: ContentSource.ai,
      );
      if (!QuestionValidator.isValid(question)) {
        throw const AiQuizException('Une question générée est invalide.');
      }
      questions.add(question);
    }
    return List<Question>.unmodifiable(questions);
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
