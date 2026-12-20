import 'level.dart';
import 'question.dart';

enum QuestionField { statement, options, correctIndex, explanation, language }

class QuestionDraft {
  const QuestionDraft({
    this.statement = '',
    this.options = const ['', '', '', ''],
    this.correctIndex,
    this.explanation = '',
    this.language = '',
    this.level = Level.beginner,
  });

  final String statement;
  final List<String> options;
  final int? correctIndex;
  final String explanation;
  final String language;
  final Level level;

  factory QuestionDraft.fromQuestion(Question question) {
    return QuestionDraft(
      statement: question.statement,
      options: question.options,
      correctIndex: question.correctIndex,
      explanation: question.explanation,
      language: question.language,
      level: question.level,
    );
  }
}
