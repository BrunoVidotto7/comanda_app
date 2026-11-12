import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Indicador de progresso dentro de um botão principal.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 24,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        color: AppColors.white,
      ),
    );
  }
}
