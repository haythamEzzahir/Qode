import 'package:flutter/material.dart';

import '../models/quiz_attempt.dart';

class AttemptTile extends StatelessWidget {
  const AttemptTile({super.key, required this.attempt, required this.onTap});

  final QuizAttempt attempt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
