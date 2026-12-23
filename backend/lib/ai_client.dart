import 'dart:convert';

import 'package:http/http.dart' as http;

abstract class AiClient {
  Future<String> complete(String prompt);
}

class AiClientException implements Exception {
  const AiClientException(this.message);

  final String message;

  @override
  String toString() => message;
}

class HttpAiClient implements AiClient {
  HttpAiClient({
    required this.apiKey,
    required this.client,
    String? endpoint,
    String? model,
    this.reasoningEffort,
    this.timeout = const Duration(seconds: 25),
  }) : assert(apiKey.isNotEmpty),
       endpoint = endpoint ?? _defaultEndpoint,
       model = model ?? _defaultModel;

  static const String _defaultEndpoint =
      'https://api.openai.com/v1/chat/completions';
  static const String _defaultModel = 'gpt-4o-mini';

  final String apiKey;
  final http.Client client;
  final String endpoint;
  final String model;

  /// Optional `reasoning_effort` of the provider, for example `none` to get a
  /// fast answer from a model that thinks by default. Not sent when null.
  final String? reasoningEffort;
  final Duration timeout;

  @override
  Future<String> complete(String prompt) async {
    try {
      final response = await client
          .post(
            Uri.parse(endpoint),
            headers: <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode(<String, dynamic>{
              'model': model,
              if (reasoningEffort != null) 'reasoning_effort': reasoningEffort,
              'messages': <Map<String, String>>[
                <String, String>{'role': 'user', 'content': prompt},
              ],
            }),
          )
          .timeout(timeout);

      if (response.statusCode != 200) {
        throw const AiClientException(
          'Le fournisseur IA a répondu avec une erreur.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const AiClientException('Réponse IA invalide.');
      }
      final choices = decoded['choices'];
      if (choices is! List || choices.isEmpty) {
        throw const AiClientException('Réponse IA invalide.');
      }
      final first = choices.first;
      if (first is! Map<String, dynamic>) {
        throw const AiClientException('Réponse IA invalide.');
      }
      final message = first['message'];
      if (message is! Map<String, dynamic>) {
        throw const AiClientException('Réponse IA invalide.');
      }
      final content = message['content'];
      if (content is! String || content.trim().isEmpty) {
        throw const AiClientException('Réponse IA invalide.');
      }
      return content;
    } on AiClientException {
      rethrow;
    } on FormatException {
      throw const AiClientException('Réponse IA invalide.');
    } catch (_) {
      throw const AiClientException('Le fournisseur IA est indisponible.');
    }
  }
}
