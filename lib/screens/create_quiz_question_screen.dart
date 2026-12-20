import 'package:flutter/material.dart';

class CreateQuizQuestionScreen extends StatelessWidget {
  const CreateQuizQuestionScreen({super.key, required this.quizId});

  final String quizId;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('À venir')));
  }
}
