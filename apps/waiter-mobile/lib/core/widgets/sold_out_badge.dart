import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'status_tag.dart';

class SoldOutBadge extends StatelessWidget {
  const SoldOutBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return const StatusTag(
      label: 'Esgotado',
      background: AppColors.soldOutBackground,
      foreground: AppColors.soldOutText,
    );
  }
}
