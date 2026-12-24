import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/course.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/providers/ai_quiz_provider.dart';
import 'package:qode/services/ai_quiz_service.dart';

import '../support/course_test_data.dart';
import '../support/dev3_test_data.dart';

final _aiQuestions = buildQuestions(5, source: ContentSource.ai);

/// Renvoie un provider avec un langage et un niveau déjà choisis.
AiQuizProvider _readyProvider(FakeAiQuizService service) {
  return AiQuizProvider(service: service)
    ..selectLanguage('Dart')
    ..selectLevel(Level.beginner);
}

void main() {
  group('selection', () {
    test('starts empty with 5 questions', () {
      final ai = AiQuizProvider(
        service: FakeAiQuizService(() async => _aiQuestions),
      );

      expect(ai.language, isNull);
      expect(ai.level, isNull);
      expect(ai.count, 5);
      expect(ai.isGenerating, isFalse);
      expect(ai.error, isNull);
      expect(ai.generatedQuestions, isNull);
      expect(ai.canGenerate, isFalse);
    });

    test('needs a language and a level before generating', () async {
      final service = FakeAiQuizService(() async => _aiQuestions);
      final ai = AiQuizProvider(service: service);

      ai.selectLanguage('Dart');
      expect(ai.canGenerate, isFalse);
      expect(await ai.generate(), isFalse);
      expect(service.requests, isEmpty);

      ai.selectLevel(Level.advanced);
      expect(ai.canGenerate, isTrue);
    });

    test('a prompt replaces the language', () async {
      final service = FakeAiQuizService(() async => _aiQuestions)
        ..title = 'Les boucles';
      final ai = AiQuizProvider(service: service)..selectLevel(Level.beginner);

      ai.setPrompt('   ');
      expect(ai.canGenerate, isFalse);
      ai.setPrompt('Les boucles');
      expect(ai.canGenerate, isTrue);

      expect(await ai.generate(), isTrue);
      expect(service.prompts, ['Les boucles']);
      expect(service.requests.single.language, isNull);
      expect(ai.generatedTitle, 'Les boucles');

      ai.reset();
      expect(ai.prompt, isEmpty);
      expect(ai.generatedTitle, isNull);
    });

    test('accepts only 5, 10, 15 or 20 questions (BR-13)', () {
      final ai = AiQuizProvider(
        service: FakeAiQuizService(() async => _aiQuestions),
      );

      for (final count in [5, 10, 15, 20]) {
        ai.setCount(count);
        expect(ai.count, count);
      }

      ai.setCount(7);
      expect(ai.count, 20);
    });

    test('notifies the screens on each accepted change', () {
      final ai = AiQuizProvider(
        service: FakeAiQuizService(() async => _aiQuestions),
      );
      var notifications = 0;
      ai.addListener(() => notifications++);

      ai.selectLanguage('Dart');
      ai.selectLevel(Level.beginner);
      ai.setCount(10);
      ai.setCount(7); // refusé : aucune notification
      ai.cancel();
      ai.reset();

      expect(notifications, 5);
    });
  });

  group('generate', () {
    test('sends the selection and exposes the questions', () async {
      final service = FakeAiQuizService(() async => _aiQuestions);
      final ai = _readyProvider(service)..setCount(10);

      final success = await ai.generate();

      expect(success, isTrue);
      expect(service.requests, [
        (language: 'Dart', level: Level.beginner, count: 10),
      ]);
      expect(ai.generatedQuestions, hasLength(5));
      expect(() => ai.generatedQuestions!.clear(), throwsUnsupportedError);
      expect(ai.isGenerating, isFalse);
      expect(ai.error, isNull);
    });

    test('blocks a second request while one is running', () async {
      final response = Completer<List<Question>>();
      final service = FakeAiQuizService(() => response.future);
      final ai = _readyProvider(service);

      final first = ai.generate();
      expect(ai.isGenerating, isTrue);
      expect(ai.canGenerate, isFalse);
      expect(await ai.generate(), isFalse);

      response.complete(_aiQuestions);
      expect(await first, isTrue);
      expect(service.requests, hasLength(1));
    });

    test('shows the message of the service when it fails', () async {
      final ai = _readyProvider(
        FakeAiQuizService(
          () async => throw const AiQuizException('Serveur indisponible.'),
        ),
      );

      expect(await ai.generate(), isFalse);

      expect(ai.error, 'Serveur indisponible.');
      expect(ai.generatedQuestions, isNull);
      expect(ai.isGenerating, isFalse);
      expect(ai.canGenerate, isTrue);
    });

    test('shows a generic message for an unexpected error', () async {
      final ai = _readyProvider(
        FakeAiQuizService(() async => throw Exception('secret detail')),
      );

      expect(await ai.generate(), isFalse);

      expect(ai.error, isNotEmpty);
      expect(ai.error, isNot(contains('secret detail')));
    });

    test('a retry clears the old error', () async {
      final service = FakeAiQuizService(
        () async => throw const AiQuizException('Erreur'),
      );
      final ai = _readyProvider(service);
      await ai.generate();

      service.onGenerate = () async => _aiQuestions;
      final retry = ai.generate();
      expect(ai.error, isNull);

      expect(await retry, isTrue);
      expect(ai.generatedQuestions, hasLength(5));
    });
  });

  group('stale responses', () {
    test('cancel ignores a late success', () async {
      final response = Completer<List<Question>>();
      final ai = _readyProvider(FakeAiQuizService(() => response.future));
      final result = ai.generate();

      ai.cancel();
      expect(ai.isGenerating, isFalse);

      var notifications = 0;
      ai.addListener(() => notifications++);
      response.complete(_aiQuestions);

      expect(await result, isFalse);
      expect(ai.generatedQuestions, isNull);
      expect(notifications, 0);
    });

    test('cancel ignores a late error', () async {
      final response = Completer<List<Question>>();
      final ai = _readyProvider(FakeAiQuizService(() => response.future));
      final result = ai.generate();

      ai.cancel();
      response.completeError(const AiQuizException('Trop tard'));

      expect(await result, isFalse);
      expect(ai.error, isNull);
    });

    test('an old response never replaces a newer request', () async {
      final oldResponse = Completer<List<Question>>();
      final newResponse = Completer<List<Question>>();
      final service = FakeAiQuizService(() => oldResponse.future);
      final ai = _readyProvider(service);

      final oldResult = ai.generate();
      ai.cancel();
      service.onGenerate = () => newResponse.future;
      final newResult = ai.generate();

      oldResponse.complete(buildQuestions(1));
      expect(await oldResult, isFalse);
      expect(ai.isGenerating, isTrue);
      expect(ai.generatedQuestions, isNull);

      newResponse.complete(_aiQuestions);
      expect(await newResult, isTrue);
      expect(ai.generatedQuestions, hasLength(5));
    });

    test('a response after dispose does not crash', () async {
      final response = Completer<List<Question>>();
      final ai = _readyProvider(FakeAiQuizService(() => response.future));
      final result = ai.generate();

      ai.dispose();
      response.complete(_aiQuestions);

      expect(await result, isFalse);
    });
  });

  test('selecting a language clears the old result', () async {
    final ai = _readyProvider(FakeAiQuizService(() async => _aiQuestions));
    await ai.generate();

    ai.selectLanguage('Python');

    expect(ai.language, 'Python');
    expect(ai.generatedQuestions, isNull);
    expect(ai.error, isNull);
  });

  test('reset restores the initial state', () async {
    final ai = _readyProvider(FakeAiQuizService(() async => _aiQuestions))
      ..setCount(20);
    await ai.generate();

    ai.reset();

    expect(ai.language, isNull);
    expect(ai.level, isNull);
    expect(ai.count, 5);
    expect(ai.generatedQuestions, isNull);
    expect(ai.error, isNull);
    expect(ai.isGenerating, isFalse);
  });

  group('clarification', () {
    const question = AiClarification('Quel langage ?', ['Java', 'Python']);

    AiQuizProvider unclear(FakeAiQuizService service) =>
        AiQuizProvider(service: service)
          ..setPrompt('Les classes')
          ..selectLevel(Level.beginner);

    test('the answer is sent and the questions arrive', () async {
      final service = FakeAiQuizService(() async => throw question);
      final ai = unclear(service);

      expect(await ai.generate(), isFalse);
      expect(ai.clarification, question);
      expect(ai.error, isNull);
      expect(ai.isGenerating, isFalse);
      expect(await ai.answer('  '), isFalse);
      expect(service.answers, [isEmpty]);

      service.onGenerate = () async => _aiQuestions;
      expect(await ai.answer(' Python '), isTrue);
      expect(service.answers.last, [
        (question: 'Quel langage ?', answer: 'Python'),
      ]);
      expect(service.prompts.last, 'Les classes');
      expect(ai.clarification, isNull);
    });

    test('a retry after an error keeps the answer', () async {
      final service = FakeAiQuizService(() async => throw question);
      final ai = unclear(service);
      await ai.generate();
      service.onGenerate = () async => throw const AiQuizException('Erreur');
      await ai.answer('Java');
      expect(ai.error, 'Erreur');

      service.onGenerate = () async => _aiQuestions;
      expect(await ai.generate(), isTrue);
      expect(service.answers.last.single.answer, 'Java');
    });

    test('going back forgets the question and the answers', () async {
      final service = FakeAiQuizService(() async => throw question);
      final ai = unclear(service);
      await ai.generate();
      await ai.answer('Java');
      ai.cancel();
      expect(ai.clarification, isNull);

      await ai.generate();
      expect(service.answers.last, isEmpty);
    });
  });

  group('course quiz', () {
    test('sends the chosen parts and names the quiz', () async {
      final service = FakeAiQuizService(() async => _aiQuestions)
        ..title = 'Titre IA';
      final ai = AiQuizProvider(service: service)..selectLevel(Level.beginner);
      final course = testCourse();

      for (final (parts, title) in [
        (course.parts.sublist(1, 2), 'TCP et UDP'),
        (course.parts.sublist(0, 2), 'Le modèle OSI + 1 partie'),
        (course.parts, 'Les réseaux'),
      ]) {
        ai.selectCourseParts(course, parts);
        expect(await ai.generate(), isTrue);
        expect(ai.generatedTitle, title);
      }
      expect(service.requests.first.language, 'Réseaux');
      expect(service.courseParts.first, [
        (title: 'TCP et UDP', text: 'TCP est fiable\nIPv4 : 32 bits'),
      ]);
      expect(service.courseParts.last, hasLength(3));

      ai.selectCourseParts(course, []);
      expect(ai.canGenerate, isFalse);
    });

    test('keeps the text under the limit of the server', () async {
      final service = FakeAiQuizService(() async => _aiQuestions);
      final ai = AiQuizProvider(service: service)..selectLevel(Level.beginner);
      final course = Course(
        id: 'long',
        title: 'Long',
        subject: 'Test',
        parts: const [
          CoursePart(title: 'A', summary: '', startPage: 1, endPage: 200),
          CoursePart(title: 'B', summary: '', startPage: 201, endPage: 300),
        ],
        pages: List.filled(300, 'x' * 900),
      );
      ai.selectCourseParts(course, course.parts);
      await ai.generate();

      final length = service.courseParts.single.fold(
        0,
        (sum, part) => sum + part.text.length,
      );
      expect(length, lessThanOrEqualTo(AiQuizService.maxCourseTextLength));
      expect(length, greaterThan(50000));
    });

    test('a prompt quiz afterwards does not use the course', () async {
      final service = FakeAiQuizService(() async => _aiQuestions);
      final ai = AiQuizProvider(service: service)
        ..selectCourseParts(testCourse(), testCourse().parts);
      ai
        ..reset()
        ..setPrompt('Git')
        ..selectLevel(Level.beginner);
      await ai.generate();
      expect(service.courseParts.single, isEmpty);
      expect(ai.generatedTitle, isNull);
    });
  });
}
