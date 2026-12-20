import 'package:flutter/material.dart';

class ShareQuizScreen extends StatelessWidget {
  const ShareQuizScreen({super.key, required this.quizId});

  final String quizId;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('À venir')));
  }
}
