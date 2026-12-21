import 'dart:convert';

import 'package:qode_backend/ai_client.dart';

class FakeAiClient implements AiClient {
  FakeAiClient([List<String> responses = const <String>[]]) {
    contents.addAll(responses);
  }

  final List<String> contents = <String>[];
  final List<String> prompts = <String>[];

  @override
  Future<String> complete(String prompt) async {
    prompts.add(prompt);
    final index = prompts.length - 1;
    if (index >= contents.length) {
      throw StateError('No fake response left for call $index.');
    }
    return contents[index];
  }
}

String aiContent(
  int count, {
  List<String>? options,
  int correctIndex = 0,
  String statement = 'Question',
  String explanation = 'Explication',
}) {
  final questions = <Map<String, dynamic>>[
    for (var index = 0; index < count; index++)
      <String, dynamic>{
        'statement': statement.isEmpty ? '' : '$statement $index',
        'options': options ?? <String>['A', 'B', 'C', 'D'],
        'correctIndex': correctIndex,
        'explanation': explanation.isEmpty ? '' : '$explanation $index',
      },
  ];
  return jsonEncode(<String, dynamic>{'questions': questions});
}
