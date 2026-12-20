import 'package:flutter/material.dart';

import '../models/question.dart';

class QuestionTile extends StatelessWidget {
  const QuestionTile({
    super.key,
    required this.question,
    required this.onEdit,
    required this.onDelete,
  });

  final Question question;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
