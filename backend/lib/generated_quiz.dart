import 'generated_question.dart';

class GeneratedQuiz {
  GeneratedQuiz({
    required List<GeneratedQuestion> questions,
    this.title,
    this.language,
  }) : questions = List<GeneratedQuestion>.unmodifiable(questions);

  final List<GeneratedQuestion> questions;

  /// Written by the AI for a request with a prompt, otherwise null.
  final String? title;
  final String? language;

  Map<String, dynamic> toJson() => <String, dynamic>{
    if (title != null) 'title': title,
    if (language != null) 'language': language,
    'questions': <Map<String, dynamic>>[
      for (final question in questions) question.toJson(),
    ],
  };
}
