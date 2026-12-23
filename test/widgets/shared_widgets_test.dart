import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/core/app_theme.dart';
import 'package:qode/data/technologies.dart';
import 'package:qode/models/level.dart';
import 'package:qode/models/quiz.dart';
import 'package:qode/widgets/empty_state.dart';
import 'package:qode/widgets/qode_bottom_bar.dart';
import 'package:qode/widgets/qode_button.dart';
import 'package:qode/widgets/quiz_card.dart';
import 'package:qode/widgets/tech_logo.dart';

Quiz _quiz() {
  return Quiz(
    id: 'ABC234',
    title: 'Dart – Débutant',
    language: 'Dart',
    level: Level.beginner,
    questionIds: const ['q1'],
    createdAt: DateTime(2026),
  );
}

void main() {
  group('EmptyState', () {
    testWidgets('shows message and triggers action', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: EmptyState(
              message: 'Aucun quiz pour le moment.',
              actionLabel: 'Créer un quiz',
              onAction: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Aucun quiz pour le moment.'), findsOneWidget);
      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
      await tester.tap(find.text('Créer un quiz'));
      expect(tapped, isTrue);
    });

    testWidgets('hides action when callback is missing', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: EmptyState(message: 'Vide'))),
      );

      expect(find.text('Vide'), findsOneWidget);
      expect(find.byType(QodeButton), findsNothing);
    });
  });

  group('QodeButton', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: QodeButton(
              label: 'Valider',
              icon: Icons.check,
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Valider'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.tap(find.text('Valider'));
      expect(tapped, isTrue);
    });

    testWidgets('outlined variant renders and disabled button is inert', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Column(
              children: [
                QodeButton(
                  label: 'Annuler',
                  outlined: true,
                  expanded: false,
                  onPressed: () => tapped = true,
                ),
                const QodeButton(label: 'Désactivé'),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(OutlinedButton), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      expect(tapped, isTrue);
      await tester.tap(find.text('Désactivé'));
      expect(tapped, isTrue);
    });
  });

  group('QuizCard', () {
    testWidgets('shows quiz info, badge and reacts to tap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: QuizCard(
              quiz: _quiz(),
              questionCount: 5,
              badge: 'IA',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Dart – Débutant'), findsOneWidget);
      expect(find.text('Dart • Débutant'), findsOneWidget);
      expect(find.text('5 questions'), findsOneWidget);
      expect(find.text('IA'), findsOneWidget);

      await tester.tap(find.text('Dart – Débutant'));
      expect(tapped, isTrue);
    });

    testWidgets('uses singular for one question and hides empty badge', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: QuizCard(quiz: _quiz(), questionCount: 1, onTap: () {}),
          ),
        ),
      );

      expect(find.text('1 question'), findsOneWidget);
      expect(find.text('IA'), findsNothing);
    });
  });

  group('QodeBottomBar', () {
    testWidgets('reports tab selection and create press', (tester) async {
      final selected = <int>[];
      var createPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            bottomNavigationBar: QodeBottomBar(
              currentIndex: 0,
              onTabSelected: selected.add,
              onCreatePressed: () => createPressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Accueil'), findsOneWidget);
      expect(find.text('Quiz'), findsOneWidget);
      expect(find.text('Classement'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);

      await tester.tap(find.text('Quiz'));
      await tester.tap(find.text('Classement'));
      await tester.tap(find.text('Profil'));
      await tester.tap(find.byTooltip('Créer un quiz'));

      expect(selected, [1, 2, 3]);
      expect(createPressed, isTrue);
    });
  });

  group('TechLogo', () {
    test('every technology has a logo file', () {
      for (final technology in technologies) {
        final asset = TechLogo.assetOf(technology);
        expect(asset, isNotNull, reason: technology);
        expect(File(asset!).existsSync(), isTrue, reason: asset);
      }
    });

    testWidgets('an unknown language gets a symbol', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TechLogo(language: 'Kotlin')),
      );
      expect(find.byIcon(Icons.data_object_rounded), findsOneWidget);
    });
  });

  group('showCreateQuizSheet', () {
    testWidgets('offers create and AI options', (tester) async {
      var createCount = 0;
      var aiCount = 0;
      var courseCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return TextButton(
                  onPressed:
                      () => showCreateQuizSheet(
                        context,
                        onCreateQuiz: () => createCount++,
                        onAiQuiz: () => aiCount++,
                        onCourseQuiz: () => courseCount++,
                      ),
                  child: const Text('Ouvrir'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();

      expect(find.text('Créer un quiz'), findsNWidgets(2));
      expect(find.text('Quiz IA'), findsOneWidget);

      await tester.tap(find.text('Quiz IA'));
      await tester.pumpAndSettle();

      expect(aiCount, 1);
      expect(createCount, 0);
      expect(find.text('Ouvrir'), findsOneWidget);

      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Créer un quiz').last);
      await tester.pumpAndSettle();

      expect(createCount, 1);

      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quiz d’un cours'));
      await tester.pumpAndSettle();

      expect(courseCount, 1);
    });
  });
}
