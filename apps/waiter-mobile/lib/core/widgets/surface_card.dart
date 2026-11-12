import 'package:flutter/material.dart';

import '../money.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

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

/// Cartão com linhas separadas por um traço fino.
class DividedCard extends StatelessWidget {
  const DividedCard({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed)
            index == children.length - 1
                ? child
                : DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.surface),
                      ),
                    ),
                    child: child,
                  ),
        ],
      ),
    );
  }
}

/// Total de um pedido ou de uma comanda.
class TotalCard extends StatelessWidget {
  const TotalCard({required this.label, required this.totalCents, super.key});

  final String label;
  final int totalCents;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: style)),
              Text(formatBrl(totalCents), style: style),
            ],
          ),
          const Text(
            'Soma dos itens, sem impostos ou taxas.',
            style: AppText.caption,
          ),
        ],
      ),
    );
  }
}
