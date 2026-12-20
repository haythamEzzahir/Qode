import 'package:flutter/material.dart';

import '../models/question.dart';

class ReviewItem extends StatelessWidget {
  const ReviewItem({
    super.key,
    required this.question,
    required this.answer,
    required this.number,
  });

  final Question question;
  final int? answer;
  final int number;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
