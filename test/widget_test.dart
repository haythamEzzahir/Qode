import 'package:flutter_test/flutter_test.dart';
import 'package:qode/main.dart';

void main() {
  testWidgets('app starts on the Qode placeholder', (tester) async {
    await tester.pumpWidget(const QodeApp());
    expect(find.text('Qode'), findsOneWidget);
  });
}
