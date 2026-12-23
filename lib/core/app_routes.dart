class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String yourQuizzes = '/your-quizzes';
  static const String join = '/join';
  static const String quizFound = '/quiz-found';
  static const String create = '/create';
  static const String createQuestion = '/create/question';
  static const String share = '/share';
  static const String play = '/play';
  static const String leaderboard = '/leaderboard';
  static const String result = '/result';
  static const String correction = '/correction';
  static const String history = '/history';
  static const String aiQuiz = '/ai';
  static const String courses = '/courses';
  static const String course = '/course';
  static const String aiGenerating = '/ai/generating';
  static const String manageQuestions = '/manage-questions';
  static const String questionForm = '/questions/form';
  static const String technology = '/technology';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
}

class QuestionFormArgs {
  const QuestionFormArgs({required this.quizId, this.questionId});

  final String quizId;
  final String? questionId;
}
