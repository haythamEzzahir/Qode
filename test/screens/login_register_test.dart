import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qode/core/app_routes.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/providers/auth_provider.dart';
import 'package:qode/screens/login_screen.dart';
import 'package:qode/screens/register_screen.dart';
import 'package:qode/services/auth_storage.dart';

Widget _app(AuthProvider auth, {required Widget start}) {
  return ChangeNotifierProvider.value(
    value: auth,
    child: MaterialApp(
      theme: AppTheme.light(),
      home: start,
      routes: {
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.register: (_) => const RegisterScreen(),
        AppRoutes.home: (_) => const Scaffold(body: Text('Home route')),
      },
    ),
  );
}

Future<AuthProvider> _withSam() async {
  final auth = AuthProvider(storage: InMemoryAuthStorage());
  await auth.register(
    name: 'Sam',
    email: 'sam@example.com',
    password: 'secret1',
    confirmPassword: 'secret1',
  );
  await auth.logout();
  return auth;
}

Finder _field(String key) => find.byKey(ValueKey(key));

void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('LoginScreen', () {
    testWidgets('blank fields show field errors and stay on login', (
      tester,
    ) async {
      _useTallView(tester);
      final auth = AuthProvider(storage: InMemoryAuthStorage());
      await tester.pumpWidget(_app(auth, start: const LoginScreen()));

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('L’email est obligatoire.'), findsOneWidget);
      expect(find.text('Le mot de passe est obligatoire.'), findsOneWidget);
      expect(find.text('Home route'), findsNothing);
    });

    testWidgets('a wrong password shows the generic error', (tester) async {
      _useTallView(tester);
      final auth = (await tester.runAsync(_withSam))!;
      await tester.pumpWidget(_app(auth, start: const LoginScreen()));

      await tester.enterText(_field('login-email'), 'sam@example.com');
      await tester.enterText(_field('login-password'), 'wrong1');
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text(AuthProvider.invalidCredentialsMessage), findsOneWidget);
      expect(auth.isLoggedIn, isFalse);
    });

    testWidgets('typing in a field clears its error', (tester) async {
      _useTallView(tester);
      final auth = AuthProvider(storage: InMemoryAuthStorage());
      await tester.pumpWidget(_app(auth, start: const LoginScreen()));

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('login-email'), 's');
      await tester.pump();

      expect(find.text('L’email est obligatoire.'), findsNothing);
      expect(find.text('Le mot de passe est obligatoire.'), findsOneWidget);
    });

    testWidgets('valid credentials open home with no way back', (tester) async {
      _useTallView(tester);
      final auth = (await tester.runAsync(_withSam))!;
      await tester.pumpWidget(_app(auth, start: const LoginScreen()));

      await tester.enterText(_field('login-email'), ' SAM@example.com ');
      await tester.enterText(_field('login-password'), 'secret1');
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('Home route'), findsOneWidget);
      expect(auth.currentUser?.name, 'Sam');
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      expect(navigator.canPop(), isFalse);
    });

    testWidgets('the password visibility can be toggled', (tester) async {
      _useTallView(tester);
      final auth = AuthProvider(storage: InMemoryAuthStorage());
      await tester.pumpWidget(_app(auth, start: const LoginScreen()));

      TextField password() =>
          tester.widget<TextField>(_field('login-password'));
      expect(password().obscureText, isTrue);

      await tester.tap(find.byTooltip('Afficher le mot de passe'));
      await tester.pump();

      expect(password().obscureText, isFalse);
    });

    testWidgets('Créer un compte opens register', (tester) async {
      _useTallView(tester);
      final auth = AuthProvider(storage: InMemoryAuthStorage());
      await tester.pumpWidget(_app(auth, start: const LoginScreen()));

      await tester.tap(find.text('Créer un compte'));
      await tester.pumpAndSettle();

      expect(find.text('Bonjour !\nInscrivez-vous pour commencer'), findsOne);
    });
  });

  group('RegisterScreen', () {
    testWidgets('blank form shows an error on every field', (tester) async {
      _useTallView(tester);
      final auth = AuthProvider(storage: InMemoryAuthStorage());
      await tester.pumpWidget(_app(auth, start: const RegisterScreen()));

      await tester.tap(find.text('S’inscrire'));
      await tester.pumpAndSettle();

      expect(find.text('Le nom est obligatoire.'), findsOneWidget);
      expect(find.text('L’email est obligatoire.'), findsOneWidget);
      expect(
        find.text('Le mot de passe doit contenir au moins 6 caractères.'),
        findsOneWidget,
      );
      expect(auth.isLoggedIn, isFalse);
    });

    testWidgets('bad email and mismatched passwords are reported', (
      tester,
    ) async {
      _useTallView(tester);
      final auth = AuthProvider(storage: InMemoryAuthStorage());
      await tester.pumpWidget(_app(auth, start: const RegisterScreen()));

      await tester.enterText(_field('register-name'), 'Sam');
      await tester.enterText(_field('register-email'), 'sam@');
      await tester.enterText(_field('register-password'), 'secret1');
      await tester.enterText(_field('register-confirmPassword'), 'secret2');
      await tester.tap(find.text('S’inscrire'));
      await tester.pumpAndSettle();

      expect(find.text('Adresse email invalide.'), findsOneWidget);
      expect(
        find.text('Les mots de passe ne correspondent pas.'),
        findsOneWidget,
      );
      expect(find.text('Home route'), findsNothing);
    });

    testWidgets('an email already used is reported', (tester) async {
      _useTallView(tester);
      final auth = (await tester.runAsync(_withSam))!;
      await tester.pumpWidget(_app(auth, start: const RegisterScreen()));

      await tester.enterText(_field('register-name'), 'Other');
      await tester.enterText(_field('register-email'), 'Sam@Example.com');
      await tester.enterText(_field('register-password'), 'secret1');
      await tester.enterText(_field('register-confirmPassword'), 'secret1');
      await tester.tap(find.text('S’inscrire'));
      await tester.pumpAndSettle();

      expect(find.text('Un compte existe déjà avec cet email.'), findsOne);
    });

    testWidgets('a valid form logs in and opens home with no way back', (
      tester,
    ) async {
      _useTallView(tester);
      final auth = AuthProvider(storage: InMemoryAuthStorage());
      await tester.pumpWidget(_app(auth, start: const RegisterScreen()));

      await tester.enterText(_field('register-name'), ' Sam ');
      await tester.enterText(_field('register-email'), 'sam@example.com');
      await tester.enterText(_field('register-password'), 'secret1');
      await tester.enterText(_field('register-confirmPassword'), 'secret1');
      await tester.tap(find.text('S’inscrire'));
      await tester.pumpAndSettle();

      expect(find.text('Home route'), findsOneWidget);
      expect(auth.currentUser?.name, 'Sam');
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      expect(navigator.canPop(), isFalse);
    });

    testWidgets('Se connecter returns to login', (tester) async {
      _useTallView(tester);
      final auth = AuthProvider(storage: InMemoryAuthStorage());
      await tester.pumpWidget(_app(auth, start: const LoginScreen()));
      await tester.tap(find.text('Créer un compte'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('Bon retour !\nRavi de vous revoir.'), findsOneWidget);
    });
  });
}
