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
}
