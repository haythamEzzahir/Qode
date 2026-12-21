class GeneratedQuestion {
  GeneratedQuestion({
    required this.statement,
    required List<String> options,
    required this.correctIndex,
    required this.explanation,
  }) : options = List<String>.unmodifiable(options);

  final String statement;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'statement': statement,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
  };
}
