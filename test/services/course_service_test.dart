import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qode/services/course_service.dart';

final _pages = ['Garde', 'Les couches. ' * 20];

Map<String, dynamic> _course([Map<String, dynamic> part = const {}]) => {
  'title': 'Les réseaux',
  'subject': 'Réseaux',
  'parts': [
    {
      'title': 'Le modèle OSI',
      'summary': 'Les sept couches.',
      'startPage': 2,
      'endPage': 2,
      ...part,
    },
  ],
};

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

CourseService _service(
  Future<http.Response> Function(http.Request request) answer, {
  Duration timeout = const Duration(seconds: 5),
}) => CourseService(
  baseUrl: Uri.parse('http://10.0.2.2:8080'),
  client: MockClient(answer),
  timeout: timeout,
);

Matcher _throwsCourse(String message) => throwsA(
  isA<CourseException>().having((e) => e.message, 'message', contains(message)),
);

void main() {
  test('sends the pages and returns the course', () async {
    http.Request? captured;
    final course = await _service((request) async {
      captured = request;
      return _json(_course());
    }).analyze(_pages);

    expect(captured!.url.toString(), 'http://10.0.2.2:8080/api/course');
    expect(jsonDecode(captured!.body), {'pages': _pages});
    expect(course.title, 'Les réseaux');
    expect(course.pagesOf(course.parts.single), [_pages[1]]);
  });

  test('refuses a scanned PDF without a network call', () async {
    final service = _service((_) async => fail('No call expected'));
    await expectLater(
      service.analyze(['', ' ', 'Page 3']),
      _throwsCourse('scanné'),
    );
  });

  test('shortens a very long course', () async {
    http.Request? captured;
    final course = await _service((request) async {
      captured = request;
      return _json(_course());
    }).analyze(['a' * 100000, 'b' * 100000, 'fin']);

    final sent = (jsonDecode(captured!.body) as Map)['pages'] as List;
    expect(sent.join().length, lessThanOrEqualTo(120000));
    expect(sent.last, 'fin');
    expect(course.pages, sent);
  });

  test('shows the message of the server', () async {
    final service = _service(
      (_) async => _json({'error': 'Ce n’est pas un cours.'}, 400),
    );
    await expectLater(service.analyze(_pages), _throwsCourse('pas un cours'));
  });

  test('refuses an invalid answer', () async {
    for (final body in <Object>[
      [],
      {'title': 'Sans parties'},
      {..._course(), 'parts': <Object>[]},
      _course({'endPage': 3}),
      _course({'startPage': 0}),
      _course({'title': ' '}),
    ]) {
      final service = _service((_) async => _json(body));
      await expectLater(
        service.analyze(_pages),
        _throwsCourse('invalide'),
        reason: '$body',
      );
    }
  });

  test('explains a network error and a timeout', () async {
    await expectLater(
      _service(
        (_) async => throw http.ClientException('offline'),
      ).analyze(_pages),
      _throwsCourse('contacter'),
    );
    await expectLater(
      _service((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return _json(_course());
      }, timeout: const Duration(milliseconds: 10)).analyze(_pages),
      _throwsCourse('expiré'),
    );
  });
}
