import 'package:flutter/material.dart';

class QuizFoundScreen extends StatelessWidget {
  const QuizFoundScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('À venir')));
  }
}
