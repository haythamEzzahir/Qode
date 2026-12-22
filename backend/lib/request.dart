class RequestValidationException implements Exception {
  const RequestValidationException(this.field, this.message);

  final String field;
  final String message;

  @override
  String toString() => message;
}

class GenerationRequest {
  const GenerationRequest({
    required this.language,
    required this.level,
    required this.count,
  });

  static const Set<String> allowedLevels = <String>{
    'beginner',
    'intermediate',
    'advanced',
  };
  static const List<int> allowedCounts = <int>[5, 10, 15, 20];

  final String language;
  final String level;
  final int count;

  factory GenerationRequest.fromJson(Map<String, dynamic> json) {
    final rawLanguage = json['language'];
    if (rawLanguage is! String || rawLanguage.trim().isEmpty) {
      throw const RequestValidationException(
        'language',
        'Le langage est obligatoire.',
      );
    }
    final language = rawLanguage.trim();
    if (language.length > 30) {
      throw const RequestValidationException(
        'language',
        'Le langage est trop long (30 caractères max).',
      );
    }

    final rawLevel = json['level'];
    if (rawLevel is! String || !allowedLevels.contains(rawLevel)) {
      throw const RequestValidationException(
        'level',
        'Le niveau est invalide.',
      );
    }

    final rawCount = json['count'];
    if (rawCount is! int || !allowedCounts.contains(rawCount)) {
      throw const RequestValidationException(
        'count',
        'Le nombre de questions est invalide.',
      );
    }

    return GenerationRequest(
      language: language,
      level: rawLevel,
      count: rawCount,
    );
  }
}
