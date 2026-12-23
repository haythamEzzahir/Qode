import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/providers/ai_quiz_provider.dart';
import 'package:qode/services/ai_quiz_service.dart';

import '../support/dev3_test_data.dart';

final _aiQuestions = buildQuestions(5, source: ContentSource.ai);

/// Returns a provider with a language and a level already selected.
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
      ai.setCount(7); // refused: no notification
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
}
