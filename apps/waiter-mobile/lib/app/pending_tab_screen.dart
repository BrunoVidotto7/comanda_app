import 'package:flutter/material.dart';

import 'theme.dart';

/// Aba provisória, substituída na etapa 4C.
class PendingTabScreen extends StatelessWidget {
  const PendingTabScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Esta tela será construída na etapa 4C.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: AppColors.muted),
          ),
        ),
      ),
    );
  }
}
