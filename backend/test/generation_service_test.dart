import 'dart:convert';

import 'package:qode_backend/ai_client.dart';
import 'package:qode_backend/generation_service.dart';
import 'package:qode_backend/request.dart';
import 'package:test/test.dart';

import 'support/fake_ai_client.dart';

class _FailingAiClient implements AiClient {
  var calls = 0;

  @override
  Future<String> complete(String prompt) async {
    calls++;
    throw const AiClientException('Le fournisseur IA est indisponible.');
  }
}

void main() {
  const request = GenerationRequest(
    language: 'Dart',
    level: 'beginner',
    count: 2,
  );

  test('returns validated questions from a valid response', () async {
    final ai = FakeAiClient(<String>[aiContent(2)]);
    final questions = await GenerationService(aiClient: ai).generate(request);

    expect(questions, hasLength(2));
    expect(questions.first.statement, 'Question 0');
    expect(questions.first.options, <String>['A', 'B', 'C', 'D']);
    expect(questions.first.correctIndex, 0);
    expect(ai.prompts, hasLength(1));
    expect(ai.prompts.single, contains('Dart'));
    expect(ai.prompts.single, contains('Débutant'));
    expect(ai.prompts.single, contains('2'));
  });

  test('retries once when the first output is malformed', () async {
    final ai = FakeAiClient(<String>['not json', aiContent(2)]);
    final questions = await GenerationService(aiClient: ai).generate(request);

    expect(questions, hasLength(2));
    expect(ai.prompts, hasLength(2));
  });

  test('fails after two invalid outputs', () async {
    final ai = FakeAiClient(<String>['not json', 'still not json']);
    await expectLater(
      GenerationService(aiClient: ai).generate(request),
      throwsA(isA<GenerationException>()),
    );
    expect(ai.prompts, hasLength(2));
  });

  test('rejects a wrong number of questions', () async {
    final ai = FakeAiClient(<String>[aiContent(1), aiContent(1)]);
    await expectLater(
      GenerationService(aiClient: ai).generate(request),
      throwsA(isA<GenerationException>()),
    );
  });

  test('rejects a question without exactly four options', () async {
    final bad = aiContent(2, options: <String>['A', 'B', 'C']);
    final ai = FakeAiClient(<String>[bad, bad]);
    await expectLater(
      GenerationService(aiClient: ai).generate(request),
      throwsA(isA<GenerationException>()),
    );
  });

  test('rejects duplicate options ignoring case', () async {
    final bad = aiContent(2, options: <String>['A', 'a', 'C', 'D']);
    final ai = FakeAiClient(<String>[bad, bad]);
    await expectLater(
      GenerationService(aiClient: ai).generate(request),
      throwsA(isA<GenerationException>()),
    );
  });

  test('rejects an out-of-range correctIndex', () async {
    final bad = aiContent(2, correctIndex: 4);
    final ai = FakeAiClient(<String>[bad, bad]);
    await expectLater(
      GenerationService(aiClient: ai).generate(request),
      throwsA(isA<GenerationException>()),
    );
  });

  test('rejects blank and over-long text fields', () async {
    final blank = aiContent(2, statement: '', explanation: '');
    final tooLong = aiContent(2, statement: 'S' * 300, explanation: 'E' * 500);
    final ai = FakeAiClient(<String>[blank, tooLong]);
    await expectLater(
      GenerationService(aiClient: ai).generate(request),
      throwsA(isA<GenerationException>()),
    );
  });

  test('checks lengths after trimming', () async {
    final content = jsonEncode(<String, dynamic>{
      'questions': <Map<String, dynamic>>[
        for (var index = 0; index < 2; index++)
          <String, dynamic>{
            'statement': ' ${'S' * 299} ',
            'options': <String>[' A ', 'B', 'C', 'D'],
            'correctIndex': 0,
            'explanation': ' ${'E' * 499} ',
          },
      ],
    });
    final ai = FakeAiClient(<String>[content]);
    final questions = await GenerationService(aiClient: ai).generate(request);

    expect(questions.first.statement.length, 299);
    expect(questions.first.explanation.length, 499);
    expect(questions.first.options.first, 'A');
  });

  test('does not retry a provider failure', () async {
    final ai = _FailingAiClient();
    await expectLater(
      GenerationService(aiClient: ai).generate(request),
      throwsA(isA<AiClientException>()),
    );
    expect(ai.calls, 1);
  });
}
