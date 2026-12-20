import 'package:flutter/material.dart';

class CorrectionScreen extends StatelessWidget {
  const CorrectionScreen({super.key, required this.attemptId});

  final String attemptId;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('À venir')));
  }
}
