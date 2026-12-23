import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qode_backend/ai_client.dart';
import 'package:test/test.dart';

const String _endpoint = 'https://api.example.com/v1/chat/completions';
const String _content = '{"questions":[]}';

String _envelope(String content) => jsonEncode(<String, dynamic>{
  'choices': <Map<String, dynamic>>[
    <String, dynamic>{
      'message': <String, dynamic>{'content': content},
    },
  ],
});

void main() {
  test('posts an authenticated request and returns the AI content', () async {
    http.Request? captured;
    final mock = MockClient((request) async {
      captured = request;
      return http.Response(
        _envelope(_content),
        200,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });
    final client = HttpAiClient(
      apiKey: 'test-key',
      client: mock,
      endpoint: _endpoint,
      model: 'test-model',
    );

    expect(await client.complete('Ma question'), _content);
    expect(captured!.method, 'POST');
    expect(captured!.url.toString(), _endpoint);
    expect(captured!.headers['Authorization'], 'Bearer test-key');
    final body = jsonDecode(captured!.body) as Map<String, dynamic>;
    expect(body['model'], 'test-model');
    expect(body.containsKey('reasoning_effort'), isFalse);
    final messages = body['messages'] as List<dynamic>;
    expect((messages.first as Map<String, dynamic>)['content'], 'Ma question');
  });

  test('sends the reasoning effort when it is set', () async {
    Object? sent;
    final mock = MockClient((request) async {
      sent = (jsonDecode(request.body) as Map)['reasoning_effort'];
      return http.Response(_envelope(_content), 200);
    });
    final client = HttpAiClient(
      apiKey: 'test-key',
      client: mock,
      reasoningEffort: 'none',
    );

    await client.complete('prompt');
    expect(sent, 'none');
  });

  test('maps a provider error without exposing the key', () async {
    final mock = MockClient(
      (_) async => http.Response('{"error":"unauthorized"}', 401),
    );
    final client = HttpAiClient(apiKey: 'test-key', client: mock);

    await expectLater(
      client.complete('prompt'),
      throwsA(
        isA<AiClientException>().having(
          (error) => error.message,
          'message',
          isNot(contains('test-key')),
        ),
      ),
    );
  });

  test('maps malformed provider JSON', () async {
    final mock = MockClient((_) async => http.Response('not json', 200));
    final client = HttpAiClient(apiKey: 'test-key', client: mock);

    await expectLater(
      client.complete('prompt'),
      throwsA(isA<AiClientException>()),
    );
  });

  test('maps a network failure', () async {
    final mock = MockClient((_) async => throw http.ClientException('offline'));
    final client = HttpAiClient(apiKey: 'test-key', client: mock);

    await expectLater(
      client.complete('prompt'),
      throwsA(isA<AiClientException>()),
    );
  });
}
