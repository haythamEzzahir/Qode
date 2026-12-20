import 'package:flutter/material.dart';

class ScoreSummary extends StatelessWidget {
  const ScoreSummary({
    super.key,
    required this.score,
    required this.total,
    required this.percent,
  });

  final int score;
  final int total;
  final double percent;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
