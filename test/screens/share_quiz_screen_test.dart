import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qode/screens/share_quiz_screen.dart';

import 'create_flow_test_app.dart';

const _screen = ShareQuizScreen(quizId: testQuizId);
const _shareChannel = MethodChannel('dev.fluttercommunity.plus/share');

void main() {
  testWidgets('shows the title, code and invite link (BR-12)', (tester) async {
    await pumpScreen(tester, catalog: testCatalog(), screen: _screen);

    expect(find.text('Mon quiz'), findsOneWidget);
    expect(find.text(testQuizId), findsOneWidget);
    expect(find.text('https://qode.app/q/$testQuizId'), findsOneWidget);
  });

  testWidgets('copies the code, then the link, with feedback', (tester) async {
    final calls = mockChannel(tester, SystemChannels.platform);
    await pumpScreen(tester, catalog: testCatalog(), screen: _screen);

    await tester.tap(find.byTooltip('Copier le code'));
    await tester.pumpAndSettle();
    expect(find.text('Code copié.'), findsOneWidget);

    await tester.tap(find.byTooltip('Copier le lien'));
    await tester.pumpAndSettle();
    expect(find.text('Lien copié.'), findsOneWidget);

    final copied = [
      for (final call in calls)
        if (call.method == 'Clipboard.setData')
          (call.arguments as Map<Object?, Object?>)['text'],
    ];
    expect(copied, [testQuizId, 'https://qode.app/q/$testQuizId']);
  });

  testWidgets('opens the phone share menu with the code', (tester) async {
    final calls = mockChannel(tester, _shareChannel, result: 'some.app');
    await pumpScreen(tester, catalog: testCatalog(), screen: _screen);

    await tapText(tester, 'Partager le lien');

    final arguments = calls.single.arguments as Map<Object?, Object?>;
    expect(arguments['text'], contains(testQuizId));
    expect(find.text('Quiz partagé.'), findsOneWidget);
  });

  testWidgets('reports a share error', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _shareChannel,
      (call) async => throw PlatformException(code: 'error'),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _shareChannel,
        null,
      ),
    );
    await pumpScreen(tester, catalog: testCatalog(), screen: _screen);

    await tapText(tester, 'Partager le lien');

    expect(
      find.text('Partage impossible. Copiez le lien à la place.'),
      findsOneWidget,
    );
  });

  testWidgets('goes back home', (tester) async {
    await pumpScreen(tester, catalog: testCatalog(), screen: _screen);

    await tapText(tester, 'Retour à l’accueil');

    expect(find.text('Route /home'), findsOneWidget);
  });
}
