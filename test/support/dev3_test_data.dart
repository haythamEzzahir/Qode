import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/models/quiz.dart';
import 'package:qode/services/ai_quiz_service.dart';

/// Builds a valid question. The right answer is always option B (index 1).
Question buildQuestion(
  int number, {
  ContentSource source = ContentSource.manual,
}) {
  return Question(
    id: 'q$number',
    statement: 'Énoncé $number',
    options: ['A$number', 'B$number', 'C$number', 'D$number'],
    correctIndex: 1,
    explanation: 'Explication $number',
    language: 'Dart',
    level: Level.beginner,
    source: source,
  );
}

/// Builds [count] questions: q1, q2, q3...
List<Question> buildQuestions(
  int count, {
  ContentSource source = ContentSource.manual,
}) {
  return [
    for (var number = 1; number <= count; number++)
      buildQuestion(number, source: source),
  ];
}

/// Builds a quiz that contains the given questions.
Quiz buildQuiz({
  String code = 'ABC234',
  String title = 'Quiz de test',
  List<Question> questions = const [],
  ContentSource source = ContentSource.manual,
}) {
  return Quiz(
    id: code,
    title: title,
    language: 'Dart',
    level: Level.beginner,
    questionIds: [for (final question in questions) question.id],
    source: source,
    createdAt: DateTime(2026),
  );
}

/// AI service without network: the test decides what [generate] does.
class FakeAiQuizService extends AiQuizService {
  FakeAiQuizService(this.onGenerate)
    : super(baseUrl: Uri.parse('http://localhost'));

  /// Can be replaced during a test (example: fail first, then succeed).
  Future<List<Question>> Function() onGenerate;

  /// The requests received, in order.
  final List<({String? language, Level level, int count})> requests = [];

  /// The prompt of each request.
  final List<String> prompts = [];

  /// The answers sent with each request.
  final List<List<AiAnswer>> answers = [];

  /// The course parts sent with each request.
  final List<List<CourseExcerpt>> courseParts = [];

  /// Title written by the AI.
  String? title;

  @override
  Future<AiQuizResult> generate({
    required Level level,
    required int count,
    String? language,
    String prompt = '',
    List<AiAnswer> answers = const [],
    List<CourseExcerpt> courseParts = const [],
  }) async {
    prompts.add(prompt);
    this.answers.add(answers);
    this.courseParts.add(courseParts);
    requests.add((language: language, level: level, count: count));
    return AiQuizResult(questions: await onGenerate(), title: title);
  }
}
