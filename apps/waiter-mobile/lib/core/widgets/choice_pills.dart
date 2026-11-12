import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PillChoice {
  const PillChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// Filtros em linha, usados sobre o cabeçalho escuro.
class ChoicePills extends StatelessWidget {
  const ChoicePills({required this.choices, super.key});

  final List<PillChoice> choices;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          spacing: 8,
          children: [for (final choice in choices) _Pill(choice)],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.choice);

  final PillChoice choice;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: choice.selected,
      child: Material(
        color: choice.selected ? AppColors.white : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: choice.selected ? AppColors.white : AppColors.muted,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: choice.onTap,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            child: Text(
              choice.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: choice.selected ? AppColors.ink : AppColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
