import 'package:qode_backend/request.dart';
import 'package:test/test.dart';

void main() {
  test('parses and trims a valid request', () {
    final request = GenerationRequest.fromJson(<String, dynamic>{
      'language': ' Dart ',
      'level': 'advanced',
      'count': 10,
    });

    expect(request.language, 'Dart');
    expect(request.level, 'advanced');
    expect(request.count, 10);
  });

  test('rejects a blank language', () {
    expect(
      () => GenerationRequest.fromJson(<String, dynamic>{
        'language': '   ',
        'level': 'beginner',
        'count': 5,
      }),
      throwsA(
        isA<RequestValidationException>().having(
          (error) => error.field,
          'field',
          'language',
        ),
      ),
    );
  });

  test('rejects an over-long language', () {
    expect(
      () => GenerationRequest.fromJson(<String, dynamic>{
        'language': 'D' * 31,
        'level': 'beginner',
        'count': 5,
      }),
      throwsA(isA<RequestValidationException>()),
    );
  });

  test('rejects an unknown level', () {
    expect(
      () => GenerationRequest.fromJson(<String, dynamic>{
        'language': 'Dart',
        'level': 'expert',
        'count': 5,
      }),
      throwsA(
        isA<RequestValidationException>().having(
          (error) => error.field,
          'field',
          'level',
        ),
      ),
    );
  });

  test('rejects a count outside the allowed values', () {
    expect(
      () => GenerationRequest.fromJson(<String, dynamic>{
        'language': 'Dart',
        'level': 'beginner',
        'count': 7,
      }),
      throwsA(
        isA<RequestValidationException>().having(
          (error) => error.field,
          'field',
          'count',
        ),
      ),
    );
  });

  test('rejects a non-integer count', () {
    expect(
      () => GenerationRequest.fromJson(<String, dynamic>{
        'language': 'Dart',
        'level': 'beginner',
        'count': 5.0,
      }),
      throwsA(isA<RequestValidationException>()),
    );
  });

  test('accepts a prompt without a language', () {
    final request = GenerationRequest.fromJson(<String, dynamic>{
      'prompt': '  Les branches Git ',
      'language': ' ',
      'level': 'beginner',
      'count': 5,
    });
    expect(request.prompt, 'Les branches Git');
    expect(request.language, isNull);
  });

  test('rejects an over-long or invalid prompt', () {
    for (final prompt in <Object>['P' * 501, 12]) {
      expect(
        () => GenerationRequest.fromJson(<String, dynamic>{
          'prompt': prompt,
          'language': 'Dart',
          'level': 'beginner',
          'count': 5,
        }),
        throwsA(
          isA<RequestValidationException>().having(
            (error) => error.field,
            'field',
            'prompt',
          ),
        ),
      );
    }
  });

  test('parses clarifications and rejects invalid ones', () {
    GenerationRequest parse(Object? clarifications) =>
        GenerationRequest.fromJson(<String, dynamic>{
          'prompt': 'Les classes',
          'level': 'beginner',
          'count': 5,
          'clarifications': clarifications,
        });
    const valid = <String, dynamic>{'question': 'Quel ?', 'answer': ' Java '};

    expect(parse(null).clarifications, isEmpty);
    expect(parse(<Object>[valid]).clarifications.single.answer, 'Java');
    for (final invalid in <Object>[
      'Java',
      <Object>['Java'],
      <Object>[valid, valid, valid],
      <Object>[
        <String, dynamic>{'question': 'Quel ?', 'answer': ' '},
      ],
      <Object>[
        <String, dynamic>{'question': 'Quel ?', 'answer': 'J' * 301},
      ],
    ]) {
      expect(
        () => parse(invalid),
        throwsA(isA<RequestValidationException>()),
        reason: '$invalid',
      );
    }
  });

  test('parses course parts without a language and checks their size', () {
    GenerationRequest parse(Object? parts) => GenerationRequest.fromJson(
      <String, dynamic>{'level': 'beginner', 'count': 5, 'courseParts': parts},
    );
    Map<String, dynamic> part(String text) => <String, dynamic>{
      'title': ' TCP ',
      'text': text,
    };

    expect(parse(<Object>[part('Fiable')]).courseParts.single, (
      title: 'TCP',
      text: 'Fiable',
    ));
    for (final invalid in <Object>[
      'TCP',
      <Object>[],
      <Object>[part(' ')],
      <Object>[part('T' * 30001), part('T' * 30000)],
      <Object>[for (var i = 0; i < 21; i++) part('T')],
    ]) {
      expect(() => parse(invalid), throwsA(isA<RequestValidationException>()));
    }
  });
}
