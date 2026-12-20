import 'package:flutter/material.dart';

class AiLevelScreen extends StatelessWidget {
  const AiLevelScreen({super.key, required this.language});

  final String language;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('À venir')));
  }
}
