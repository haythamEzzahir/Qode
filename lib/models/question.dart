import 'content_source.dart';
import 'level.dart';

class Question {
  Question({
    required this.id,
    required this.statement,
    required List<String> options,
    required this.correctIndex,
    required this.explanation,
    required this.language,
    required this.level,
    this.source = ContentSource.manual,
  }) : options = List.unmodifiable(options);

  final String id;
  final String statement;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String language;
  final Level level;
  final ContentSource source;

  Question copyWith({
    String? id,
    String? statement,
    List<String>? options,
    int? correctIndex,
    String? explanation,
    String? language,
    Level? level,
    ContentSource? source,
  }) {
    return Question(
      id: id ?? this.id,
      statement: statement ?? this.statement,
      options: options ?? this.options,
      correctIndex: correctIndex ?? this.correctIndex,
      explanation: explanation ?? this.explanation,
      language: language ?? this.language,
      level: level ?? this.level,
      source: source ?? this.source,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'statement': statement,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
      'language': language,
      'level': level.apiValue,
      'source': source.name,
    };
  }

  factory Question.fromJson(
    Map<String, dynamic> json, {
    required String id,
    required String language,
    required Level level,
    ContentSource source = ContentSource.ai,
  }) {
    final statement = json['statement'];
    final rawOptions = json['options'];
    final correctIndex = json['correctIndex'];
    final explanation = json['explanation'];

    if (statement is! String ||
        rawOptions is! List ||
        correctIndex is! int ||
        explanation is! String) {
      throw const FormatException('Invalid question JSON');
    }

    final options = <String>[];
    for (final option in rawOptions) {
      if (option is! String) {
        throw const FormatException('Invalid question options');
      }
      options.add(option);
    }

    return Question(
      id: id,
      statement: statement,
      options: options,
      correctIndex: correctIndex,
      explanation: explanation,
      language: language,
      level: level,
      source: source,
    );
  }
}
