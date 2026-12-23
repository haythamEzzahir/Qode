import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/app_routes.dart';
import 'core/app_theme.dart';
import 'data/demo_dataset.dart';
import 'providers/ai_quiz_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/course_provider.dart';
import 'providers/history_provider.dart';
import 'providers/quiz_catalog_provider.dart';
import 'providers/quiz_session_provider.dart';
import 'screens/ai_generating_screen.dart';
import 'screens/ai_quiz_screen.dart';
import 'screens/correction_screen.dart';
import 'screens/course_screen.dart';
import 'screens/courses_screen.dart';
import 'screens/create_quiz_details_screen.dart';
import 'screens/create_quiz_question_screen.dart';
import 'screens/enter_code_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/manage_questions_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/play_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/question_form_screen.dart';
import 'screens/quiz_found_screen.dart';
import 'screens/register_screen.dart';
import 'screens/result_screen.dart';
import 'screens/share_quiz_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/technology_screen.dart';
import 'screens/your_quizzes_screen.dart';
import 'services/ai_quiz_service.dart';
import 'services/course_service.dart';

const String _aiBackendUrl = String.fromEnvironment(
  'AI_BACKEND_URL',
  defaultValue: 'http://10.0.2.2:8080',
);

void main() {
  runApp(const QodeApp());
}

class QodeApp extends StatelessWidget {
  const QodeApp({super.key, this.initialRoute = AppRoutes.splash});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create:
              (_) => QuizCatalogProvider(
                seedQuestions: seedQuestions,
                seedQuizzes: seedQuizzes,
              ),
        ),
        ChangeNotifierProvider(create: (_) => QuizSessionProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
        ChangeNotifierProvider(
          create:
              (_) => AiQuizProvider(
                service: AiQuizService(baseUrl: Uri.parse(_aiBackendUrl)),
              ),
        ),
        ChangeNotifierProvider(
          create:
              (_) => CourseProvider(
                service: CourseService(baseUrl: Uri.parse(_aiBackendUrl)),
              ),
        ),
      ],
      child: MaterialApp(
        title: 'Qode',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        initialRoute: initialRoute,
        onGenerateRoute: _onGenerateRoute,
        // Screens without an AppBar also get the iOS-style system chrome.
        builder:
            (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: AppTheme.overlayStyle,
              child: child!,
            ),
      ),
    );
  }
}

Route<dynamic> _onGenerateRoute(RouteSettings settings) {
  final name = settings.name;
  switch (name) {
    case AppRoutes.splash:
      return _page(settings, const SplashScreen());
    case AppRoutes.onboarding:
      return _page(settings, const OnboardingScreen());
    case AppRoutes.login:
      return _page(settings, const LoginScreen());
    case AppRoutes.register:
      return _page(settings, const RegisterScreen());
    case AppRoutes.home:
      return _page(settings, const HomeScreen());
    case AppRoutes.yourQuizzes:
      return _page(settings, const YourQuizzesScreen());
    case AppRoutes.join:
      return _page(settings, const EnterCodeScreen());
    case AppRoutes.quizFound:
      return _page(
        settings,
        QuizFoundScreen(code: _stringArg(settings.arguments)),
      );
    case AppRoutes.create:
      return _page(settings, const CreateQuizDetailsScreen());
    case AppRoutes.createQuestion:
      return _page(
        settings,
        CreateQuizQuestionScreen(quizId: _stringArg(settings.arguments)),
      );
    case AppRoutes.share:
      return _page(
        settings,
        ShareQuizScreen(quizId: _stringArg(settings.arguments)),
      );
    case AppRoutes.play:
      return _page(settings, const PlayScreen());
    case AppRoutes.leaderboard:
      return _page(settings, const LeaderboardScreen());
    case AppRoutes.result:
      return _page(
        settings,
        ResultScreen(attemptId: _stringArg(settings.arguments)),
      );
    case AppRoutes.correction:
      return _page(
        settings,
        CorrectionScreen(attemptId: _stringArg(settings.arguments)),
      );
    case AppRoutes.history:
      return _page(settings, const HistoryScreen());
    case AppRoutes.aiQuiz:
      final language = _stringArg(settings.arguments);
      return _page(
        settings,
        AiQuizScreen(language: language.isEmpty ? null : language),
      );
    case AppRoutes.aiGenerating:
      return _page(settings, const AiGeneratingScreen());
    case AppRoutes.courses:
      return _page(settings, const CoursesScreen());
    case AppRoutes.course:
      return _page(
        settings,
        CourseScreen(courseId: _stringArg(settings.arguments)),
      );
    case AppRoutes.manageQuestions:
      return _page(
        settings,
        ManageQuestionsScreen(quizId: _stringArg(settings.arguments)),
      );
    case AppRoutes.questionForm:
      final arguments = settings.arguments;
      final args =
          arguments is QuestionFormArgs
              ? arguments
              : const QuestionFormArgs(quizId: '');
      return _page(settings, QuestionFormScreen(args: args));
    case AppRoutes.technology:
      return _page(
        settings,
        TechnologyScreen(technology: _stringArg(settings.arguments)),
      );
    case AppRoutes.profile:
      return _page(settings, const ProfileScreen());
    case AppRoutes.editProfile:
      return _page(settings, const EditProfileScreen());
    default:
      return _page(
        settings,
        const Scaffold(body: Center(child: Text('Page introuvable'))),
      );
  }
}

MaterialPageRoute<void> _page(RouteSettings settings, Widget child) {
  return MaterialPageRoute<void>(settings: settings, builder: (_) => child);
}

String _stringArg(Object? arguments) {
  return arguments is String ? arguments : '';
}
