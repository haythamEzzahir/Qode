import 'package:http/http.dart' as http;

import '../models/level.dart';
import '../models/question.dart';

class AiQuizException implements Exception {
  const AiQuizException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AiQuizService {
  AiQuizService({
    required this.baseUrl,
    this.client,
    this.timeout = const Duration(seconds: 60),
  });

  static const List<int> allowedCounts = [5, 10, 15, 20];

  final Uri baseUrl;
  final http.Client? client;
  final Duration timeout;

  Future<List<Question>> generate({
    required String language,
    required Level level,
    required int count,
  }) {
    throw const AiQuizException(
      'La génération IA n’est pas encore disponible.',
    );
  }
}
