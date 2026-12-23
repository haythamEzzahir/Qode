/// Shortens the longest [texts] so that all of them together have at most
/// [maxLength] characters. Short texts are kept whole, so every page of a long
/// course is still represented.
List<String> fitTexts(List<String> texts, int maxLength) {
  final lengths = [for (final text in texts) text.length]..sort();
  var remaining = maxLength;
  var limit = 0;
  for (final (index, length) in lengths.indexed) {
    final share = remaining ~/ (lengths.length - index);
    if (length > share) {
      limit = share;
      break;
    }
    remaining -= length;
    limit = length;
  }
  return [
    for (final text in texts)
      text.length > limit ? text.substring(0, limit) : text,
  ];
}
