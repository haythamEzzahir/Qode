import 'package:qode/models/content_source.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/question.dart';
import 'package:qode/models/quiz.dart';
import 'package:qode/services/ai_quiz_service.dart';

/// Crée une question valide. La bonne réponse est toujours B (index 1).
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

/// Crée [count] questions : q1, q2, q3...
List<Question> buildQuestions(
  int count, {
  ContentSource source = ContentSource.manual,
}) {
  return [
    for (var number = 1; number <= count; number++)
      buildQuestion(number, source: source),
  ];
}

/// Crée un quiz avec les questions données.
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

/// Service IA sans réseau : le test décide du résultat de [generate].
class FakeAiQuizService extends AiQuizService {
  FakeAiQuizService(this.onGenerate)
    : super(baseUrl: Uri.parse('http://localhost'));

  /// Remplaçable pendant un test (exemple : échec, puis succès).
  Future<List<Question>> Function() onGenerate;

  /// Demandes reçues, dans l'ordre.
  final List<({String? language, Level level, int count})> requests = [];

  /// Description envoyée avec chaque demande.
  final List<String> prompts = [];

  /// Réponses envoyées avec chaque demande.
  final List<List<AiAnswer>> answers = [];

  /// Parties de cours envoyées avec chaque demande.
  final List<List<CourseExcerpt>> courseParts = [];

  /// Titre écrit par l'IA.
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
