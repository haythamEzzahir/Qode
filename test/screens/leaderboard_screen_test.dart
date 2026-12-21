import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/screens/leaderboard_screen.dart';

Widget _app() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: const LeaderboardScreen(),
    routes: <String, WidgetBuilder>{
      AppRoutes.home: (_) => const Scaffold(body: Text('Home route')),
      AppRoutes.yourQuizzes: (_) => const Scaffold(body: Text('Quizzes route')),
      AppRoutes.create: (_) => const Scaffold(body: Text('Create route')),
      AppRoutes.aiLanguage: (_) => const Scaffold(body: Text('AI route')),
    },
  );
}

void _prepare(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('shows weekly data and switches to all time', (tester) async {
    _prepare(tester);
    await tester.pumpWidget(_app());

    expect(find.text('Semaine'), findsOneWidget);
    expect(find.text('Tout temps'), findsOneWidget);
    expect(find.text('Top 3'), findsOneWidget);
    expect(find.text('Classement complet'), findsOneWidget);
    expect(find.text('Maysara B.'), findsNWidgets(2));
    expect(find.text('Lina B.'), findsOneWidget);

    await tester.tap(find.text('Tout temps'));
    await tester.pumpAndSettle();

    expect(find.text('Haytham E.'), findsNWidgets(2));
    expect(find.text('Nora D.'), findsOneWidget);
    expect(find.text('Lina B.'), findsNothing);
  });

  testWidgets('bottom bar opens Home', (tester) async {
    _prepare(tester);
    await tester.pumpWidget(_app());

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(find.text('Home route'), findsOneWidget);
  });

  testWidgets('bottom bar opens Quizzes', (tester) async {
    _prepare(tester);
    await tester.pumpWidget(_app());

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Quizzes route'), findsOneWidget);
  });

  testWidgets('create button opens the AI quiz option', (tester) async {
    _prepare(tester);
    await tester.pumpWidget(_app());

    await tester.tap(find.byTooltip('Créer un quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Quiz IA'), findsOneWidget);
    await tester.tap(find.text('Quiz IA'));
    await tester.pumpAndSettle();
    expect(find.text('AI route'), findsOneWidget);
  });
}
