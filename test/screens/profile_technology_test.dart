import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/main.dart';
import 'package:qode/providers/auth_provider.dart';
import 'package:qode/providers/history_provider.dart';
import 'package:qode/providers/quiz_session_provider.dart';
import 'package:qode/screens/ai_quiz_screen.dart';
import 'package:qode/screens/home_screen.dart';
import 'package:qode/screens/leaderboard_screen.dart';
import 'package:qode/screens/login_screen.dart';
import 'package:qode/screens/play_screen.dart';
import 'package:qode/screens/profile_screen.dart';
import 'package:qode/screens/result_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/dev2_test_data.dart';

/// Opens the real app on Home with a logged in user.
Future<BuildContext> _openHome(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(430, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const QodeApp());
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  await tester.pumpAndSettle();
  final context = tester.element(find.byType(HomeScreen));
  await context.read<AuthProvider>().register(
    name: 'Sam Test',
    email: 'sam@example.com',
    password: 'secret1',
    confirmPassword: 'secret1',
  );
  await tester.pumpAndSettle();
  return tester.element(find.byType(HomeScreen));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a technology lists its three levels and starts one', (
    tester,
  ) async {
    final home = await _openHome(tester);
    final session = home.read<QuizSessionProvider>();

    await _tap(tester, find.text('SQL'));
    final tops = [
      for (final level in ['Débutant', 'Intermédiaire', 'Avancé'])
        tester.getTopLeft(find.text('SQL – $level')).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.text('Résultat'), findsNothing);

    await _tap(tester, find.text('SQL – Avancé'));
    expect(find.byType(PlayScreen), findsOneWidget);
    expect(session.questions, hasLength(5));
    expect(session.questions.every((q) => q.language == 'SQL'), isTrue);
  });

  testWidgets('a technology shows the last result and opens the AI quiz', (
    tester,
  ) async {
    final home = await _openHome(tester);
    home.read<HistoryProvider>().add(testAttempt());

    await _tap(tester, find.text('Dart').last);
    await _tap(tester, find.text('Résultat'));
    expect(find.byType(ResultScreen), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Quiz IA'));
    expect(find.byType(AiQuizScreen), findsOneWidget);
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Dart'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('the profile shows the account and the results', (tester) async {
    final home = await _openHome(tester);
    await _tap(tester, find.text('Profil'));

    expect(find.text('Sam Test'), findsOneWidget);
    expect(find.text('sam@example.com'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('–'), findsNWidgets(2));

    if (!home.mounted) fail('Home was closed');
    home.read<HistoryProvider>().add(testAttempt());
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('–'), findsNothing);

    await _tap(tester, find.text('Classement'));
    expect(find.byType(LeaderboardScreen), findsOneWidget);
  });

  testWidgets('name and email can be changed', (tester) async {
    await _openHome(tester);
    await _tap(tester, find.text('Profil'));
    await _tap(tester, find.text('Modifier le profil'));

    final email = find.byKey(const ValueKey('profile-email'));
    await tester.enterText(email, 'wrong');
    await _tap(tester, find.text('Enregistrer'));
    expect(find.text('Adresse email invalide.'), findsOneWidget);

    await tester.enterText(email, 'samira@example.com');
    await tester.enterText(
      find.byKey(const ValueKey('profile-name')),
      'Samira',
    );
    await _tap(tester, find.text('Enregistrer'));

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Samira'), findsOneWidget);
    expect(find.text('samira@example.com'), findsOneWidget);
    expect(find.text('Profil mis à jour.'), findsOneWidget);
  });

  testWidgets('logout asks first, then opens login', (tester) async {
    await _openHome(tester);
    await _tap(tester, find.text('Profil'));

    await _tap(tester, find.text('Se déconnecter'));
    await _tap(tester, find.text('Annuler'));
    expect(find.byType(ProfileScreen), findsOneWidget);

    await _tap(tester, find.text('Se déconnecter'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Se déconnecter'));
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
