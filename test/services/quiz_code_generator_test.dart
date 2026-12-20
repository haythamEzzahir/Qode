import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:qode/services/quiz_code_generator.dart';

void main() {
  group('QuizCodeGenerator (BR-10)', () {
    test('alphabet excludes ambiguous characters', () {
      expect(QuizCodeGenerator.length, 6);
      expect(QuizCodeGenerator.alphabet.length, 32);
      for (final char in ['I', 'O', '0', '1']) {
        expect(QuizCodeGenerator.alphabet.contains(char), isFalse);
      }
    });

    test('generates 6 characters from the alphabet', () {
      final code = QuizCodeGenerator.generate();
      expect(code.length, QuizCodeGenerator.length);
      for (final rune in code.runes) {
        expect(
          QuizCodeGenerator.alphabet.contains(String.fromCharCode(rune)),
          isTrue,
        );
      }
    });

    test('is deterministic with a seeded Random', () {
      final first = QuizCodeGenerator.generate(random: Random(42));
      final second = QuizCodeGenerator.generate(random: Random(42));
      expect(first, second);
    });

    test('normalize trims and upper-cases', () {
      expect(QuizCodeGenerator.normalize('  dart26 '), 'DART26');
      expect(QuizCodeGenerator.normalize('AbC234'), 'ABC234');
      expect(QuizCodeGenerator.normalize(''), '');
    });
  });
}
