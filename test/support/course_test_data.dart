import 'dart:async';
import 'dart:typed_data';

import 'package:qode/models/course.dart';
import 'package:qode/providers/course_provider.dart';
import 'package:qode/services/auth_storage.dart';
import 'package:qode/services/course_service.dart';

/// Three parts on four pages. The first page is only a cover.
Course testCourse({String id = 'c1', String title = 'Les réseaux'}) => Course(
  id: id,
  title: title,
  subject: 'Réseaux',
  parts: const [
    CoursePart(
      title: 'Le modèle OSI',
      summary: 'Les sept couches.',
      startPage: 2,
      endPage: 2,
    ),
    CoursePart(title: 'TCP et UDP', summary: '', startPage: 3, endPage: 4),
    CoursePart(
      title: 'Adressage IPv4',
      summary: 'Les masques.',
      startPage: 4,
      endPage: 4,
    ),
  ],
  pages: const ['Garde', 'Sept couches', 'TCP est fiable', 'IPv4 : 32 bits'],
);

/// Course service without network: the test decides what [onAnalyze] does.
class FakeCourseService extends CourseService {
  FakeCourseService(this.onAnalyze)
    : super(baseUrl: Uri.parse('http://localhost'));

  Future<Course> Function() onAnalyze;
  final List<List<String>> requests = [];

  @override
  Future<Course> analyze(List<String> pages) {
    requests.add(pages);
    return onAnalyze();
  }
}

/// A provider where the user picks a small PDF at once.
CourseProvider testCourseProvider({
  Future<Course> Function()? onAnalyze,
  AuthStorage? storage,
  Future<Uint8List?> Function()? pickFile,
}) => CourseProvider(
  service: FakeCourseService(onAnalyze ?? () async => testCourse()),
  storage: storage ?? InMemoryAuthStorage(),
  pickFile: pickFile ?? () async => Uint8List(1),
  readPages: (_) async => testCourse().pages,
);
