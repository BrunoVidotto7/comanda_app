import 'package:flutter/material.dart';

import '../../app/theme.dart';

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({required this.padding, required this.child, super.key});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}
