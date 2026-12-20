import 'dart:math';

class QuizCodeGenerator {
  static const int length = 6;
  static const String alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static String generate({Random? random}) {
    final generator = random ?? Random();
    final buffer = StringBuffer();
    for (var index = 0; index < length; index++) {
      buffer.write(alphabet[generator.nextInt(alphabet.length)]);
    }
    return buffer.toString();
  }

  static String normalize(String input) => input.trim().toUpperCase();
}
