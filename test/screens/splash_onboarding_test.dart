import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/providers/auth_provider.dart';
import 'package:qode/screens/onboarding_screen.dart';
import 'package:qode/screens/splash_screen.dart';
import 'package:qode/services/auth_storage.dart';

Widget _app(AuthProvider auth, {Widget start = const SplashScreen()}) {
  return ChangeNotifierProvider.value(
    value: auth,
    child: MaterialApp(
      theme: AppTheme.light(),
      home: start,
      routes: {
        AppRoutes.onboarding: (_) => const OnboardingScreen(),
        AppRoutes.login: (_) => const Scaffold(body: Text('Login route')),
        AppRoutes.home: (_) => const Scaffold(body: Text('Home route')),
      },
    ),
  );
}

Future<AuthProvider> _loggedIn(InMemoryAuthStorage storage) async {
  final auth = AuthProvider(storage: storage);
  await auth.register(
    name: 'Sam',
    email: 'sam@example.com',
    password: 'secret1',
    confirmPassword: 'secret1',
  );
  return AuthProvider(storage: storage);
}

void main() {
  group('SplashScreen', () {
    testWidgets('shows the logo name, then onboarding on first launch', (
      tester,
    ) async {
      final auth = AuthProvider(storage: InMemoryAuthStorage());

      await tester.pumpWidget(_app(auth));
      expect(find.text('Qode'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Bienvenue sur Qode !'), findsOneWidget);
      expect(auth.isInitialized, isTrue);
    });

    testWidgets(
      'opens login when onboarding was seen but nobody is logged in',
      (tester) async {
        final auth = AuthProvider(
          storage: InMemoryAuthStorage({
            AuthStorageKeys.onboardingSeen: 'true',
          }),
        );

        await tester.pumpWidget(_app(auth));
        await tester.pumpAndSettle();

        expect(find.text('Login route'), findsOneWidget);
      },
    );

    testWidgets('opens home when a session is saved', (tester) async {
      final storage = InMemoryAuthStorage({
        AuthStorageKeys.onboardingSeen: 'true',
      });
      final auth = await tester.runAsync(() => _loggedIn(storage));

      await tester.pumpWidget(_app(auth!));
      await tester.pumpAndSettle();

      expect(find.text('Home route'), findsOneWidget);
    });

    testWidgets('replaces itself so Back cannot return to it', (tester) async {
      final auth = AuthProvider(
        storage: InMemoryAuthStorage({AuthStorageKeys.onboardingSeen: 'true'}),
      );

      await tester.pumpWidget(_app(auth));
      await tester.pumpAndSettle();

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      expect(navigator.canPop(), isFalse);
    });
  });

  group('OnboardingScreen', () {
    testWidgets('walks the 3 pages, then Commencer stores the flag', (
      tester,
    ) async {
      final storage = InMemoryAuthStorage();
      final auth = AuthProvider(storage: storage);

      await tester.pumpWidget(_app(auth, start: const OnboardingScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Bienvenue sur Qode !'), findsOneWidget);
      expect(find.byTooltip('Commencer'), findsNothing);

      await tester.tap(find.byTooltip('Suivant'));
      await tester.pumpAndSettle();
      expect(find.text('Le défi quiz ultime'), findsOneWidget);

      await tester.tap(find.byTooltip('Suivant'));
      await tester.pumpAndSettle();
      expect(find.text('Testez-vous avec Qode'), findsOneWidget);

      await tester.tap(find.byTooltip('Commencer'));
      await tester.pumpAndSettle();

      expect(find.text('Login route'), findsOneWidget);
      expect(auth.hasSeenOnboarding, isTrue);
      expect(storage.values[AuthStorageKeys.onboardingSeen], 'true');
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      expect(navigator.canPop(), isFalse);
    });

    testWidgets('Passer skips straight to login and stores the flag', (
      tester,
    ) async {
      final storage = InMemoryAuthStorage();
      final auth = AuthProvider(storage: storage);

      await tester.pumpWidget(_app(auth, start: const OnboardingScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Passer'));
      await tester.pumpAndSettle();

      expect(find.text('Login route'), findsOneWidget);
      expect(storage.values[AuthStorageKeys.onboardingSeen], 'true');
    });

    testWidgets('pages can be swiped', (tester) async {
      final auth = AuthProvider(storage: InMemoryAuthStorage());

      await tester.pumpWidget(_app(auth, start: const OnboardingScreen()));
      await tester.pumpAndSettle();

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Le défi quiz ultime'), findsOneWidget);
    });
  });
}
