class RequestValidationException implements Exception {
  const RequestValidationException(this.field, this.message);

  final String field;
  final String message;

  @override
  String toString() => message;
}

/// A question the AI asked about an unclear prompt, and the user's answer.
typedef Clarification = ({String question, String answer});

class GenerationRequest {
  const GenerationRequest({
    required this.level,
    required this.count,
    this.language,
    this.prompt,
    this.clarifications = const <Clarification>[],
  });

  static const int maxPromptLength = 500;

  /// After this many answers, the AI must generate the quiz.
  static const int maxClarifications = 2;
  static const int maxClarificationLength = 300;

  static const Set<String> allowedLevels = <String>{
    'beginner',
    'intermediate',
    'advanced',
  };
  static const List<int> allowedCounts = <int>[5, 10, 15, 20];

  /// Null when the user only wrote a [prompt]: the AI then finds the language.
  final String? language;

  /// What the user wants in the quiz, in their own words, or null.
  final String? prompt;
  final List<Clarification> clarifications;
  final String level;
  final int count;

  factory GenerationRequest.fromJson(Map<String, dynamic> json) {
    final prompt = _optionalText(json['prompt'], 'prompt');
    if (prompt != null && prompt.length > maxPromptLength) {
      throw const RequestValidationException(
        'prompt',
        'La demande est trop longue ($maxPromptLength caractères max).',
      );
    }

    final language = _optionalText(json['language'], 'language');
    if (language == null && prompt == null) {
      throw const RequestValidationException(
        'language',
        'Le langage est obligatoire.',
      );
    }
    if (language != null && language.length > 30) {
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
      prompt: prompt,
      clarifications: _clarifications(json['clarifications']),
      level: rawLevel,
      count: rawCount,
    );
  }

  static List<Clarification> _clarifications(Object? value) {
    const invalid = RequestValidationException(
      'clarifications',
      'La réponse est invalide ($maxClarificationLength caractères max).',
    );
    if (value == null) return const <Clarification>[];
    if (value is! List || value.length > maxClarifications) throw invalid;
    return <Clarification>[
      for (final item in value)
        if (item
            case {
              'question': final String question,
              'answer': final String answer,
            }
            when question.length <= maxClarificationLength &&
                answer.trim().isNotEmpty &&
                answer.length <= maxClarificationLength)
          (question: question.trim(), answer: answer.trim())
        else
          throw invalid,
    ];
  }

  /// Trimmed text, or null when it is missing or blank.
  static String? _optionalText(Object? value, String field) {
    if (value == null) return null;
    if (value is! String) {
      throw RequestValidationException(field, 'Requête invalide.');
    }
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}
