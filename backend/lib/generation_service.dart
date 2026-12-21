import 'dart:convert';

import 'ai_client.dart';
import 'generated_question.dart';
import 'request.dart';

class GenerationException implements Exception {
  const GenerationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _InvalidAiOutput implements Exception {
  const _InvalidAiOutput();
}

class GenerationService {
  GenerationService({required this.aiClient});

  static const int maxAttempts = 2;
  static const int maxStatementLength = 300;
  static const int maxOptionLength = 120;
  static const int maxExplanationLength = 500;
  static const GenerationException _invalidOutput = GenerationException(
    'Le fournisseur IA a renvoyé une réponse invalide.',
  );

  final AiClient aiClient;

  Future<List<GeneratedQuestion>> generate(GenerationRequest request) async {
    final prompt = _buildPrompt(request);
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final content = await aiClient.complete(prompt);
        return _parse(content, request.count);
      } on _InvalidAiOutput {
        if (attempt == maxAttempts - 1) throw _invalidOutput;
      } on FormatException {
        if (attempt == maxAttempts - 1) throw _invalidOutput;
      }
    }
    throw _invalidOutput;
  }

  String _buildPrompt(GenerationRequest request) {
    final levelLabel = switch (request.level) {
      'beginner' => 'Débutant',
      'intermediate' => 'Intermédiaire',
      _ => 'Avancé',
    };
    return 'Génère exactement ${request.count} questions de programmation '
        'en français sur ${request.language}, niveau $levelLabel. '
        'Réponds uniquement avec un objet JSON de la forme : '
        '{"questions":[{"statement":"...","options":["A","B","C","D"],'
        '"correctIndex":0,"explanation":"..."}]}. '
        'Chaque question doit avoir exactement 4 options distinctes, '
        'un seul correctIndex entre 0 et 3, et une explication courte.';
  }

  List<GeneratedQuestion> _parse(String content, int count) {
    final decoded = jsonDecode(_stripCodeFences(content));
    if (decoded is! Map<String, dynamic>) throw const _InvalidAiOutput();
    final rawQuestions = decoded['questions'];
    if (rawQuestions is! List || rawQuestions.length != count) {
      throw const _InvalidAiOutput();
    }
    final questions = <GeneratedQuestion>[];
    for (final item in rawQuestions) {
      questions.add(_parseQuestion(item));
    }
    return List<GeneratedQuestion>.unmodifiable(questions);
  }

  GeneratedQuestion _parseQuestion(Object? item) {
    if (item is! Map<String, dynamic>) throw const _InvalidAiOutput();

    final rawStatement = item['statement'];
    if (rawStatement is! String) throw const _InvalidAiOutput();
    final statement = rawStatement.trim();
    if (statement.isEmpty || statement.length > maxStatementLength) {
      throw const _InvalidAiOutput();
    }

    final rawOptions = item['options'];
    if (rawOptions is! List || rawOptions.length != 4) {
      throw const _InvalidAiOutput();
    }
    final options = <String>[];
    for (final rawOption in rawOptions) {
      if (rawOption is! String) throw const _InvalidAiOutput();
      final option = rawOption.trim();
      if (option.isEmpty || option.length > maxOptionLength) {
        throw const _InvalidAiOutput();
      }
      options.add(option);
    }
    final normalized = options.map((option) => option.toLowerCase()).toSet();
    if (normalized.length != options.length) throw const _InvalidAiOutput();

    final correctIndex = item['correctIndex'];
    if (correctIndex is! int || correctIndex < 0 || correctIndex > 3) {
      throw const _InvalidAiOutput();
    }

    final rawExplanation = item['explanation'];
    if (rawExplanation is! String) throw const _InvalidAiOutput();
    final explanation = rawExplanation.trim();
    if (explanation.isEmpty || explanation.length > maxExplanationLength) {
      throw const _InvalidAiOutput();
    }

    return GeneratedQuestion(
      statement: statement,
      options: options,
      correctIndex: correctIndex,
      explanation: explanation,
    );
  }

  String _stripCodeFences(String content) {
    var text = content.trim();
    if (text.startsWith('```')) {
      final firstBreak = text.indexOf('\n');
      if (firstBreak != -1) text = text.substring(firstBreak + 1);
      final lastFence = text.lastIndexOf('```');
      if (lastFence != -1) text = text.substring(0, lastFence);
    }
    return text.trim();
  }
}
