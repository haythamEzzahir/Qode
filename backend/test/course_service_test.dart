import 'dart:convert';

import 'package:qode_backend/ai_json.dart';
import 'package:qode_backend/course_service.dart';
import 'package:qode_backend/request.dart';
import 'package:test/test.dart';

import 'support/fake_ai_client.dart';

const _request = CourseRequest(<String>['Garde', 'Les couches', '', 'TCP']);

String _analysis([Map<String, dynamic> part = const <String, dynamic>{}]) =>
    jsonEncode(<String, dynamic>{
      'title': ' Réseaux ',
      'subject': 'Réseaux',
      'parts': <Map<String, dynamic>>[
        <String, dynamic>{
          'title': 'Le modèle OSI',
          'summary': 'Les sept couches.',
          'startPage': 2,
          'endPage': 4,
          ...part,
        },
      ],
    });

void main() {
  test('sends the pages with their number and returns the parts', () async {
    final ai = FakeAiClient(<String>[_analysis()]);
    final course = await CourseService(aiClient: ai).analyze(_request);

    expect(course.title, 'Réseaux');
    expect(course.parts.single.title, 'Le modèle OSI');
    expect(course.parts.single.startPage, 2);
    expect(ai.prompts.single, contains('[Page 2]\nLes couches'));
    // The empty page is not sent, but the next one keeps its number.
    expect(ai.prompts.single, isNot(contains('[Page 3]')));
    expect(ai.prompts.single, contains('[Page 4]\nTCP'));
  });

  test('asks again when the pages do not exist', () async {
    for (final bad in <Map<String, dynamic>>[
      <String, dynamic>{'endPage': 5},
      <String, dynamic>{'startPage': 0},
      <String, dynamic>{'startPage': 4, 'endPage': 2},
      <String, dynamic>{'startPage': '2'},
      <String, dynamic>{'title': ''},
    ]) {
      final ai = FakeAiClient(<String>[_analysis(bad), _analysis()]);
      final course = await CourseService(aiClient: ai).analyze(_request);
      expect(course.parts, hasLength(1), reason: '$bad');
      expect(ai.prompts, hasLength(2), reason: '$bad');
    }
  });

  test('fails after two invalid answers', () async {
    const empty = '{"title":"Réseaux","subject":"Réseaux","parts":[]}';
    await expectLater(
      CourseService(
        aiClient: FakeAiClient(<String>[empty, empty]),
      ).analyze(_request),
      throwsA(isA<GenerationException>()),
    );
  });

  test('a missing summary or subject does not block the course', () async {
    final ai = FakeAiClient(<String>[
      '{"title":"Réseaux","parts":[{"title":"OSI","startPage":1,"endPage":1}]}',
    ]);
    final course = await CourseService(aiClient: ai).analyze(_request);
    expect(course.subject, 'Cours');
    expect(course.parts.single.summary, isEmpty);
  });

  test('refuses a document that is not a course', () async {
    final ai = FakeAiClient(<String>['{"refused":true}']);
    await expectLater(
      CourseService(aiClient: ai).analyze(_request),
      throwsA(isA<RequestValidationException>()),
    );
    expect(ai.prompts, hasLength(1));
  });

  test('checks the size of the request', () {
    CourseRequest parse(Object? pages) =>
        CourseRequest.fromJson(<String, dynamic>{'pages': pages});

    expect(parse(<String>['', 'a' * 200]).pages, hasLength(2));
    for (final invalid in <Object?>[
      null,
      <Object>[1],
      <String>['trop court'],
      <String>['a' * 120001],
      List<String>.filled(401, 'a'),
    ]) {
      expect(() => parse(invalid), throwsA(isA<RequestValidationException>()));
    }
  });
}
