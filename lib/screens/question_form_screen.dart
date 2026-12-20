import 'package:flutter/material.dart';

import '../core/app_routes.dart';

class QuestionFormScreen extends StatelessWidget {
  const QuestionFormScreen({super.key, required this.args});

  final QuestionFormArgs args;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('À venir')));
  }
}
