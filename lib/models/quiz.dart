import 'content_source.dart';
import 'level.dart';

class Quiz {
  Quiz({
    required this.id,
    required this.title,
    required this.language,
    required this.level,
    required List<String> questionIds,
    this.source = ContentSource.manual,
    required this.createdAt,
  }) : questionIds = List.unmodifiable(questionIds);

  final String id;
  final String title;
  final String language;
  final Level level;
  final List<String> questionIds;
  final ContentSource source;
  final DateTime createdAt;

  String get code => id;

  Quiz copyWith({
    String? id,
    String? title,
    String? language,
    Level? level,
    List<String>? questionIds,
    ContentSource? source,
    DateTime? createdAt,
  }) {
    return Quiz(
      id: id ?? this.id,
      title: title ?? this.title,
      language: language ?? this.language,
      level: level ?? this.level,
      questionIds: questionIds ?? this.questionIds,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
