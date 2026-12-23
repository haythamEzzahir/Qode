import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/course.dart';
import 'fit_texts.dart';

class CourseException implements Exception {
  const CourseException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Asks the AI server to split a course into parts.
class CourseService {
  CourseService({
    required this.baseUrl,
    this.client,
    this.timeout = const Duration(seconds: 60),
  });

  static const int _minTextLength = 200;
  static const int _maxTextLength = 120000;

  final Uri baseUrl;
  final http.Client? client;
  final Duration timeout;

  Future<Course> analyze(List<String> pages) async {
    final textLength = pages.fold(0, (sum, page) => sum + page.trim().length);
    if (textLength < _minTextLength) {
      throw const CourseException(
        'Ce PDF ne contient pas assez de texte. Un cours scanné ou en images '
        'ne peut pas être lu.',
      );
    }
    final sentPages = fitTexts(pages, _maxTextLength);

    final httpClient = client ?? http.Client();
    try {
      final path = baseUrl.path.replaceFirst(RegExp(r'/$'), '');
      final response = await httpClient
          .post(
            baseUrl.replace(path: '$path/api/course'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'pages': sentPages}),
          )
          .timeout(timeout);
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        throw CourseException(json['error'] as String);
      }
      return _parse(json, sentPages);
    } on CourseException {
      rethrow;
    } on TimeoutException {
      throw const CourseException('L’analyse du cours a expiré. Réessayez.');
    } on http.ClientException {
      throw const CourseException('Impossible de contacter le serveur IA.');
    } on FormatException {
      throw const CourseException('La réponse du serveur IA est invalide.');
    } on TypeError {
      throw const CourseException('La réponse du serveur IA est invalide.');
    } catch (_) {
      throw const CourseException('Impossible de contacter le serveur IA.');
    } finally {
      if (client == null) httpClient.close();
    }
  }

  Course _parse(Map<String, dynamic> json, List<String> pages) {
    final course = Course.fromJson({
      ...json,
      'id': 'course-${DateTime.now().microsecondsSinceEpoch}',
      'pages': pages,
    });
    final valid =
        course.title.trim().isNotEmpty &&
        course.subject.trim().isNotEmpty &&
        course.parts.isNotEmpty &&
        course.parts.every(
          (part) =>
              part.title.trim().isNotEmpty &&
              part.startPage >= 1 &&
              part.startPage <= part.endPage &&
              part.endPage <= pages.length,
        );
    if (!valid) {
      throw const FormatException('Invalid course');
    }
    return course;
  }
}
