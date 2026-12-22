import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/widgets/confirm_dialog.dart';

Future<void> _openDialog(
  WidgetTester tester,
  ValueChanged<bool> onResult,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return TextButton(
              onPressed: () async {
                final confirmed = await confirmDialog(
                  context,
                  title: 'Supprimer la question ?',
                  message: 'Cette action est définitive.',
                );
                onResult(confirmed);
              },
              child: const Text('Ouvrir'),
            );
          },
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

void main() {
  group('confirmDialog', () {
    testWidgets('returns true when confirmed', (tester) async {
      bool? result;
      await _openDialog(tester, (value) => result = value);

      expect(find.text('Supprimer la question ?'), findsOneWidget);
      expect(find.text('Cette action est définitive.'), findsOneWidget);

      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('returns false when cancelled', (tester) async {
      bool? result;
      await _openDialog(tester, (value) => result = value);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('returns false when dismissed outside', (tester) async {
      bool? result;
      await _openDialog(tester, (value) => result = value);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });
  });
}
