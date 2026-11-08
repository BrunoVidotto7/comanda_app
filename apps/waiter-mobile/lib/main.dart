import 'package:flutter/material.dart';

void main() {
  runApp(const ComandaApp());
}

class ComandaApp extends StatelessWidget {
  const ComandaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Comanda',
      home: Scaffold(
        body: Center(child: Text('Comanda')),
      ),
    );
  }
}
