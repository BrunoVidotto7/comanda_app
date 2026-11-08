import 'package:flutter/material.dart';

import '../../app/theme.dart';

class SoldOutBadge extends StatelessWidget {
  const SoldOutBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.soldOutBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Esgotado',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.soldOutText,
        ),
      ),
    );
  }
}
