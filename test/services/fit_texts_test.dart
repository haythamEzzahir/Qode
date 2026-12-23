import 'package:flutter_test/flutter_test.dart';
import 'package:qode/services/fit_texts.dart';

void main() {
  test('keeps texts that fit', () {
    expect(fitTexts(['aa', '', 'bbb'], 5), ['aa', '', 'bbb']);
    expect(fitTexts([], 5), isEmpty);
  });

  test('shortens only the longest texts', () {
    final texts = fitTexts(['a' * 2, 'b' * 100, 'c' * 50, 'd' * 5], 27);
    expect(texts.map((text) => text.length), [2, 10, 10, 5]);
  });

  test('never exceeds the limit', () {
    for (var limit = 0; limit < 60; limit++) {
      final texts = fitTexts(['a' * 7, 'b' * 31, 'c' * 13, 'd' * 13], limit);
      expect(texts.join().length, lessThanOrEqualTo(limit));
    }
  });
}
