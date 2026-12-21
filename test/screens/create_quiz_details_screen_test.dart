import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/models/level.dart';
import 'package:qode/providers/quiz_catalog_provider.dart';
import 'package:qode/screens/create_quiz_details_screen.dart';

import 'create_flow_test_app.dart';

void main() {
  testWidgets('blank form shows one error per field and creates nothing', (
    tester,
  ) async {
    final catalog = QuizCatalogProvider();
    await pumpScreen(
      tester,
      catalog: catalog,
      screen: const CreateQuizDetailsScreen(),
    );

    await tapText(tester, 'Continuer');

    expect(find.text('Le titre est obligatoire.'), findsOneWidget);
    expect(find.text('Le langage est obligatoire.'), findsOneWidget);
    expect(find.text('Le niveau est obligatoire.'), findsOneWidget);
    expect(catalog.quizzes, isEmpty);
  });

  testWidgets('valid form creates one quiz and opens the question screen', (
    tester,
  ) async {
    final catalog = QuizCatalogProvider();
    await pumpScreen(
      tester,
      catalog: catalog,
      screen: const CreateQuizDetailsScreen(),
    );

    await tester.enterText(labeledField('Nom du quiz'), 'Les bases');
    await tester.enterText(labeledField('Langage'), 'Dart');
    await tester.tap(find.byType(DropdownButton<Level>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Avancé').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Continuer');

    expect(find.text('Route /create/question'), findsOneWidget);
    expect(catalog.quizzes.single.title, 'Les bases');
    expect(catalog.quizzes.single.level, Level.advanced);
    expect(catalog.quizzes.single.code, hasLength(6));

    // Going back skips the form, so the same quiz is not created twice.
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('Départ'), findsOneWidget);
    expect(catalog.quizzes, hasLength(1));
  });

  testWidgets('a known language can be picked from the list', (tester) async {
    await pumpScreen(
      tester,
      catalog: testCatalog([testQuestion('q1')]),
      screen: const CreateQuizDetailsScreen(),
    );

    await tester.tap(find.byTooltip('Choisir un langage'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Dart');

    expect(find.widgetWithText(TextField, 'Dart'), findsOneWidget);
  });
}
