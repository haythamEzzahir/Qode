class RequestValidationException implements Exception {
  const RequestValidationException(this.field, this.message);

  final String field;
  final String message;

  @override
  String toString() => message;
}

/// A question the AI asked about an unclear prompt, and the user's answer.
typedef Clarification = ({String question, String answer});

/// One part of a course: its title and its text.
typedef CoursePart = ({String title, String text});

class GenerationRequest {
  const GenerationRequest({
    required this.level,
    required this.count,
    this.language,
    this.prompt,
    this.clarifications = const <Clarification>[],
    this.courseParts = const <CoursePart>[],
  });

  static const int maxPromptLength = 500;

  /// After this many answers, the AI must generate the quiz.
  static const int maxClarifications = 2;
  static const int maxClarificationLength = 300;

  static const int maxCourseParts = 20;
  static const int maxPartTitleLength = 100;

  /// For the text of all the course parts together.
  static const int maxCourseTextLength = 60000;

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

  /// When present, the quiz is about this course and nothing else.
  final List<CoursePart> courseParts;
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
    final courseParts = _courseParts(json['courseParts']);
    if (language == null && prompt == null && courseParts.isEmpty) {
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
      courseParts: courseParts,
      level: rawLevel,
      count: rawCount,
    );
  }

  static List<CoursePart> _courseParts(Object? value) {
    const invalid = RequestValidationException(
      'courseParts',
      'Les parties du cours sont invalides.',
    );
    if (value == null) return const <CoursePart>[];
    if (value is! List || value.length > maxCourseParts) throw invalid;
    final parts = <CoursePart>[
      for (final item in value)
        if (item case {'title': final String title, 'text': final String text}
            when title.trim().isNotEmpty &&
                title.length <= maxPartTitleLength &&
                text.trim().isNotEmpty)
          (title: title.trim(), text: text.trim())
        else
          throw invalid,
    ];
    final length = parts.fold(0, (sum, part) => sum + part.text.length);
    if (length > maxCourseTextLength) throw invalid;
    return parts;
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
