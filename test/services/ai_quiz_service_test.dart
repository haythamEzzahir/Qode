import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qode/models/level.dart';
import 'package:qode/services/ai_quiz_service.dart';

final Uri _baseUrl = Uri.parse('http://10.0.2.2:8080');

Map<String, dynamic> _question([Map<String, dynamic> overrides = const {}]) {
  return <String, dynamic>{
    'statement': 'Que fait le mot-clé final ?',
    'options': <String>['A', 'B', 'C', 'D'],
    'correctIndex': 1,
    'explanation': 'Final empêche la réassignation.',
    ...overrides,
  };
}

String _body(List<Map<String, dynamic>> questions) {
  return jsonEncode(<String, dynamic>{'questions': questions});
}

List<Map<String, dynamic>> _questions([int count = 5]) {
  return <Map<String, dynamic>>[
    for (var index = 0; index < count; index++) _question(),
  ];
}

AiQuizService _service(
  http.Client client, {
  Duration timeout = const Duration(seconds: 5),
  Uri? baseUrl,
}) {
  return AiQuizService(
    baseUrl: baseUrl ?? _baseUrl,
    client: client,
    timeout: timeout,
  );
}

void main() {
  test('sends the contract request and converts questions', () async {
    http.Request? captured;
    final mock = MockClient((request) async {
      captured = request;
      return http.Response(
        _body(_questions()),
        200,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });

    final result = await _service(
      mock,
    ).generate(language: ' Dart ', level: Level.beginner, count: 5);
    final questions = result.questions;
    expect(result.title, isNull);

    expect(captured!.method, 'POST');
    expect(captured!.url.toString(), 'http://10.0.2.2:8080/api/generate');
    expect(captured!.headers['Content-Type'], 'application/json');
    expect(captured!.headers['Accept'], 'application/json');
    expect(jsonDecode(captured!.body), <String, dynamic>{
      'language': 'Dart',
      'level': 'beginner',
      'count': 5,
    });
    expect(questions, hasLength(5));
    expect(questions.first.language, 'Dart');
    expect(questions.first.level, Level.beginner);
    expect(questions.first.source.name, 'ai');
    expect(questions.first.id, startsWith('ai-'));
    expect(questions.map((question) => question.id).toSet(), hasLength(5));
  });

  test('keeps the base URL path when building the endpoint', () async {
    http.Request? captured;
    final mock = MockClient((request) async {
      captured = request;
      return http.Response(_body(_questions()), 200);
    });

    await _service(
      mock,
      baseUrl: Uri.parse('http://10.0.2.2:8080/base'),
    ).generate(language: 'Dart', level: Level.beginner, count: 5);

    expect(captured!.url.toString(), 'http://10.0.2.2:8080/base/api/generate');
  });

  test('rejects a blank language without a network call', () async {
    var calls = 0;
    final mock = MockClient((_) async {
      calls++;
      return http.Response(_body(_questions()), 200);
    });

    await expectLater(
      _service(mock).generate(language: '   ', level: Level.beginner, count: 5),
      throwsA(isA<AiQuizException>()),
    );
    expect(calls, 0);
  });

  test('rejects an over-long language without a network call', () async {
    var calls = 0;
    final mock = MockClient((_) async {
      calls++;
      return http.Response(_body(_questions()), 200);
    });

    await expectLater(
      _service(
        mock,
      ).generate(language: 'D' * 31, level: Level.beginner, count: 5),
      throwsA(isA<AiQuizException>()),
    );
    expect(calls, 0);
  });

  test(
    'rejects a count outside allowedCounts without a network call',
    () async {
      var calls = 0;
      final mock = MockClient((_) async {
        calls++;
        return http.Response(_body(_questions()), 200);
      });

      await expectLater(
        _service(
          mock,
        ).generate(language: 'Dart', level: Level.advanced, count: 7),
        throwsA(isA<AiQuizException>()),
      );
      expect(calls, 0);
    },
  );

  test('maps a timeout to a French exception', () async {
    final mock = MockClient((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return http.Response(_body(_questions()), 200);
    });

    await expectLater(
      _service(
        mock,
        timeout: const Duration(milliseconds: 10),
      ).generate(language: 'Dart', level: Level.beginner, count: 5),
      throwsA(
        isA<AiQuizException>().having(
          (error) => error.message,
          'message',
          contains('expiré'),
        ),
      ),
    );
  });

  test('maps a network failure to a French exception', () async {
    final mock = MockClient((_) async => throw http.ClientException('offline'));

    await expectLater(
      _service(
        mock,
      ).generate(language: 'Dart', level: Level.beginner, count: 5),
      throwsA(isA<AiQuizException>()),
    );
  });

  test('uses the backend error message for a non-200 response', () async {
    final mock = MockClient(
      (_) async => http.Response(
        jsonEncode(<String, dynamic>{'error': 'Clé IA invalide.'}),
        502,
      ),
    );

    await expectLater(
      _service(
        mock,
      ).generate(language: 'Dart', level: Level.beginner, count: 5),
      throwsA(
        isA<AiQuizException>().having(
          (error) => error.message,
          'message',
          'Clé IA invalide.',
        ),
      ),
    );
  });

  test('maps malformed JSON to a French exception', () async {
    final mock = MockClient((_) async => http.Response('{', 200));

    await expectLater(
      _service(
        mock,
      ).generate(language: 'Dart', level: Level.beginner, count: 5),
      throwsA(isA<AiQuizException>()),
    );
  });

  test('rejects a wrong number of questions', () async {
    final mock = MockClient(
      (_) async => http.Response(_body(_questions(4)), 200),
    );

    await expectLater(
      _service(
        mock,
      ).generate(language: 'Dart', level: Level.beginner, count: 5),
      throwsA(isA<AiQuizException>()),
    );
  });

  test('rejects an invalid generated question', () async {
    final cases = <Map<String, dynamic>>[
      <String, dynamic>{
        'options': <String>['A', 'B', 'C'],
      },
      <String, dynamic>{'correctIndex': 4},
      <String, dynamic>{'statement': ''},
      <String, dynamic>{
        'options': <String>['A', 'a', 'C', 'D'],
      },
    ];
    final invalid = <Map<String, dynamic>>[
      for (var index = 0; index < 5; index++)
        _question(cases[index % cases.length]),
    ];
    final mock = MockClient((_) async => http.Response(_body(invalid), 200));

    await expectLater(
      _service(
        mock,
      ).generate(language: 'Dart', level: Level.beginner, count: 5),
      throwsA(
        isA<AiQuizException>().having(
          (error) => error.message,
          'message',
          contains('invalide'),
        ),
      ),
    );
  });

  test('does not close an injected client', () async {
    final mock = MockClient(
      (_) async => http.Response(_body(_questions()), 200),
    );
    final service = _service(mock);

    await service.generate(language: 'Dart', level: Level.beginner, count: 5);
    final result = await service.generate(
      language: 'Dart',
      level: Level.beginner,
      count: 5,
    );

    expect(result.questions, hasLength(5));
  });

  test('sends a prompt and reads the title and language', () async {
    http.Request? captured;
    final mock = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode(<String, dynamic>{
          'title': 'Les branches Git',
          'language': 'Git',
          'questions': _questions(),
        }),
        200,
      );
    });

    final result = await _service(
      mock,
    ).generate(prompt: ' Les branches ', level: Level.advanced, count: 5);

    expect(jsonDecode(captured!.body), <String, dynamic>{
      'prompt': 'Les branches',
      'level': 'advanced',
      'count': 5,
    });
    expect(result.title, 'Les branches Git');
    expect(result.questions.every((q) => q.language == 'Git'), isTrue);
  });

  test('a prompt works without a title or language in the answer', () async {
    final mock = MockClient(
      (_) async => http.Response(_body(_questions()), 200),
    );

    final result = await _service(
      mock,
    ).generate(prompt: 'Les API REST', level: Level.beginner, count: 5);

    expect(result.title, isNull);
    expect(result.questions.first.language, AiQuizService.defaultLanguage);
  });

  test('rejects an over-long prompt without a network call', () async {
    final mock = MockClient((_) async => fail('No call expected'));

    await expectLater(
      _service(
        mock,
      ).generate(prompt: 'P' * 501, level: Level.beginner, count: 5),
      throwsA(isA<AiQuizException>()),
    );
  });

  test('throws the question of the AI and sends the answers', () async {
    http.Request? captured;
    final mock = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode(<String, dynamic>{
          'clarification': <String, dynamic>{
            'question': 'Quelle notion ?',
            'suggestions': <Object>['Listes', '', 4],
          },
        }),
        200,
      );
    });

    await expectLater(
      _service(mock).generate(
        prompt: 'Python',
        answers: [(question: 'Quel sujet ?', answer: ' Les bases ')],
        level: Level.beginner,
        count: 5,
      ),
      throwsA(
        isA<AiClarification>()
            .having((c) => c.question, 'question', 'Quelle notion ?')
            .having((c) => c.suggestions, 'suggestions', ['Listes']),
      ),
    );
    final body = jsonDecode(captured!.body) as Map<String, dynamic>;
    expect(body['clarifications'], [
      {'question': 'Quel sujet ?', 'answer': 'Les bases'},
    ]);
  });
}
