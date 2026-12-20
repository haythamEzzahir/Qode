import 'package:flutter/material.dart';

void main() {
  runApp(const QodeApp());
}

class QodeApp extends StatelessWidget {
  const QodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qode',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: const Scaffold(body: Center(child: Text('Qode'))),
    );
  }
}
