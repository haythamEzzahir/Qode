import 'dart:convert';

import 'ai_client.dart';

/// The AI did not follow the requested format, even after a retry.
class GenerationException implements Exception {
  const GenerationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Thrown by a parser to refuse one answer of the AI.
class InvalidAiOutput implements Exception {
  const InvalidAiOutput();
}

const int maxAttempts = 2;

/// Asks the AI for a JSON object and reads it with [parse]. An invalid answer
/// is asked again once.
Future<T> completeJson<T>(
  AiClient aiClient,
  String prompt,
  T Function(Map<String, dynamic> json) parse,
) async {
  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    final content = await aiClient.complete(prompt);
    try {
      final decoded = jsonDecode(_stripCodeFences(content));
      if (decoded is Map<String, dynamic>) return parse(decoded);
    } on InvalidAiOutput {
      // Try again.
    } on FormatException {
      // Try again.
    }
  }
  throw const GenerationException(
    'Le fournisseur IA a renvoyé une réponse invalide.',
  );
}

/// Trimmed text, or null when it is missing, blank or too long.
String? shortText(Object? value, int maxLength) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty || text.length > maxLength ? null : text;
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
