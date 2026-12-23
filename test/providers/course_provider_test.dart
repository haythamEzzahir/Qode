import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/course.dart';
import 'package:qode/providers/course_provider.dart';
import 'package:qode/services/auth_storage.dart';
import 'package:qode/services/course_service.dart';
import 'package:qode/services/pdf_reader.dart';

import '../support/course_test_data.dart';

void main() {
  test('an imported course is still there after a restart', () async {
    final storage = InMemoryAuthStorage();
    final provider = testCourseProvider(storage: storage);
    expect((await provider.importPdf())?.title, 'Les réseaux');
    expect(provider.isImporting, isFalse);

    final restarted = testCourseProvider(storage: storage);
    await pumpEventQueue();
    final course = restarted.courses.single;
    expect(course.toJson(), testCourse().toJson());

    await restarted.remove(course.id);
    expect(restarted.courses, isEmpty);
    expect(await storage.read(CourseProvider.keyOf('c1')), isNull);
    final again = testCourseProvider(storage: storage);
    await pumpEventQueue();
    expect(again.courses, isEmpty);
  });

  test('the newest course comes first', () async {
    var number = 0;
    final provider = testCourseProvider(
      onAnalyze: () async => testCourse(id: 'c${++number}'),
    );
    await provider.importPdf();
    await provider.importPdf();
    expect(provider.courses.map((course) => course.id), ['c2', 'c1']);
  });

  test('a damaged course does not hide the others', () async {
    final storage = InMemoryAuthStorage();
    await testCourseProvider(storage: storage).importPdf();
    await storage.write(CourseProvider.idsKey, '["bad","c1"]');
    await storage.write(CourseProvider.keyOf('bad'), '{');

    final provider = testCourseProvider(storage: storage);
    await pumpEventQueue();
    expect(provider.courses.single.id, 'c1');
  });

  test('closing the file picker changes nothing', () async {
    final provider = testCourseProvider(pickFile: () async => null);
    expect(await provider.importPdf(), isNull);
    expect(provider.error, isNull);
    expect(provider.isImporting, isFalse);
  });

  test('shows the message of an unreadable PDF or a refused course', () async {
    final unreadable = testCourseProvider(
      pickFile: () async => throw const PdfException('PDF protégé'),
    );
    expect(await unreadable.importPdf(), isNull);
    expect(unreadable.error, 'PDF protégé');

    final refused = testCourseProvider(
      onAnalyze: () async => throw const CourseException('Pas un cours'),
    );
    await refused.importPdf();
    expect(refused.error, 'Pas un cours');
    expect(refused.courses, isEmpty);
    expect(refused.isImporting, isFalse);
  });

  test('cancel ignores a late answer', () async {
    final answer = Completer<Course>();
    final provider = testCourseProvider(onAnalyze: () => answer.future);
    final result = provider.importPdf();
    await pumpEventQueue();
    expect(provider.isImporting, isTrue);
    expect(await provider.importPdf(), isNull);

    provider.cancel();
    answer.complete(testCourse());
    expect(await result, isNull);
    expect(provider.courses, isEmpty);
    expect(provider.isImporting, isFalse);
  });

  test('an answer after dispose does not crash', () async {
    final picked = Completer<Uint8List?>();
    final provider = testCourseProvider(pickFile: () => picked.future);
    final result = provider.importPdf();
    provider.dispose();
    picked.complete(Uint8List(1));
    expect(await result, isNull);
  });
}
