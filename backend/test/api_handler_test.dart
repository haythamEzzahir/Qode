import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:qode_backend/ai_client.dart';
import 'package:qode_backend/api_handler.dart';
import 'package:qode_backend/course_service.dart';
import 'package:qode_backend/generation_service.dart';
import 'package:test/test.dart';

import 'support/fake_ai_client.dart';

class _FailingAiClient implements AiClient {
  @override
  Future<String> complete(String prompt) async {
    throw const AiClientException('Le fournisseur IA est indisponible.');
  }
}

void main() {
  late HttpServer server;
  late http.Client client;
  late Uri baseUrl;
  late FakeAiClient ai;

  setUp(() async {
    ai = FakeAiClient(<String>[aiContent(5), aiContent(5)]);
    final handler = ApiHandler(
      generationService: GenerationService(aiClient: ai),
      courseService: CourseService(aiClient: ai),
    );
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      await handler.handle(request);
    });
    client = http.Client();
    baseUrl = Uri(scheme: 'http', host: server.address.host, port: server.port);
  });

  tearDown(() async {
    client.close();
    await server.close();
  });

  Future<http.Response> post(Map<String, dynamic> body) {
    return client.post(
      baseUrl.resolve('/api/generate'),
      headers: <String, String>{'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
  }

  test('generates questions for a valid request', () async {
    final response = await post(<String, dynamic>{
      'language': 'Dart',
      'level': 'beginner',
      'count': 5,
    });

    expect(response.statusCode, 200);
    expect(response.headers['content-type'], contains('application/json'));
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final questions = decoded['questions'] as List<dynamic>;
    expect(questions, hasLength(5));
    expect(
      questions.first as Map<String, dynamic>,
      containsPair('correctIndex', 0),
    );
  });

  test('returns the title and language of a prompt', () async {
    ai.contents[0] = jsonEncode(<String, dynamic>{
      ...jsonDecode(aiContent(5)) as Map<String, dynamic>,
      'title': 'Les branches Git',
      'language': 'Git',
    });
    final response = await post(<String, dynamic>{
      'prompt': 'Les branches',
      'level': 'beginner',
      'count': 5,
    });

    expect(response.statusCode, 200);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    expect(decoded['title'], 'Les branches Git');
    expect(decoded['language'], 'Git');
    expect(decoded['questions'], hasLength(5));
  });

  test('returns the question of the AI for an unclear prompt', () async {
    ai.contents[0] =
        '{"clarification":{"question":"Quel langage ?","suggestions":["Java"]}}';
    final response = await post(<String, dynamic>{
      'prompt': 'Les classes',
      'level': 'beginner',
      'count': 5,
    });

    expect(response.statusCode, 200);
    expect(jsonDecode(response.body), <String, dynamic>{
      'clarification': <String, dynamic>{
        'question': 'Quel langage ?',
        'suggestions': <String>['Java'],
      },
    });
  });

  test('returns 400 when the prompt is not about programming', () async {
    ai.contents[0] = '{"refused":true}';
    final response = await post(<String, dynamic>{
      'prompt': 'La coupe du monde de football',
      'level': 'beginner',
      'count': 5,
    });

    expect(response.statusCode, 400);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    expect(decoded['error'], contains('programmation'));
  });

  test('splits a course into parts', () async {
    final analysis = <String, dynamic>{
      'title': 'Réseaux',
      'subject': 'Réseaux',
      'parts': <Map<String, dynamic>>[
        <String, dynamic>{
          'title': 'Le modèle OSI',
          'summary': 'Les sept couches.',
          'startPage': 1,
          'endPage': 1,
        },
      ],
    };
    ai.contents[0] = jsonEncode(analysis);
    final response = await client.post(
      baseUrl.resolve('/api/course'),
      body: jsonEncode(<String, dynamic>{
        'pages': <String>['Les couches du modèle OSI. ' * 10],
      }),
    );

    expect(response.statusCode, 200);
    expect(jsonDecode(response.body), analysis);
  });

  test('returns 405 for a wrong method', () async {
    final response = await client.get(baseUrl.resolve('/api/generate'));

    expect(response.statusCode, 405);
    expect(response.headers['allow'], contains('POST'));
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    expect(decoded, containsPair('error', isA<String>()));
  });

  test('returns 404 for an unknown route', () async {
    final response = await client.post(baseUrl.resolve('/unknown'), body: '{}');

    expect(response.statusCode, 404);
  });

  test('returns 400 for malformed JSON', () async {
    final response = await client.post(
      baseUrl.resolve('/api/generate'),
      body: '{',
    );

    expect(response.statusCode, 400);
  });

  test('returns 400 for an invalid field', () async {
    final response = await post(<String, dynamic>{
      'language': '',
      'level': 'beginner',
      'count': 5,
    });

    expect(response.statusCode, 400);
    expect(response.body, contains('Le langage est obligatoire.'));
  });

  test('returns 502 when the AI output stays invalid', () async {
    ai.contents
      ..clear()
      ..add('not json')
      ..add('still not json');

    final response = await post(<String, dynamic>{
      'language': 'Dart',
      'level': 'beginner',
      'count': 5,
    });

    expect(response.statusCode, 502);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    expect(decoded, containsPair('error', isA<String>()));
  });

  test('returns 502 when the AI provider fails', () async {
    final failingServer = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    final handler = ApiHandler(
      generationService: GenerationService(aiClient: _FailingAiClient()),
      courseService: CourseService(aiClient: _FailingAiClient()),
    );
    failingServer.listen((request) async {
      await handler.handle(request);
    });
    final failingClient = http.Client();
    try {
      final response = await failingClient.post(
        Uri(
          scheme: 'http',
          host: failingServer.address.host,
          port: failingServer.port,
        ).resolve('/api/generate'),
        headers: <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode(<String, dynamic>{
          'language': 'Dart',
          'level': 'beginner',
          'count': 5,
        }),
      );

      expect(response.statusCode, 502);
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      expect(decoded, containsPair('error', isA<String>()));
    } finally {
      failingClient.close();
      await failingServer.close();
    }
  });
}
