import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.buttonSize = 44,
    this.emphasizeIncrease = false,
    super.key,
  });

  final int value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final String decreaseLabel;
  final String increaseLabel;
  final double buttonSize;
  final bool emphasizeIncrease;

  Widget _button({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    required bool emphasized,
  }) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: Size.square(buttonSize),
        minimumSize: Size.square(buttonSize),
        backgroundColor: emphasized ? AppColors.primary : AppColors.white,
        foregroundColor: emphasized ? AppColors.white : AppColors.ink,
        disabledBackgroundColor: emphasized
            ? AppColors.border
            : AppColors.white,
        disabledForegroundColor: AppColors.outline,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: emphasized
              ? BorderSide.none
              : const BorderSide(color: AppColors.borderStrong),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(
          icon: Icons.remove,
          label: decreaseLabel,
          onPressed: onDecrease,
          emphasized: false,
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
        _button(
          icon: Icons.add,
          label: increaseLabel,
          onPressed: onIncrease,
          emphasized: emphasizeIncrease,
        ),
      ],
    );
  }
}
