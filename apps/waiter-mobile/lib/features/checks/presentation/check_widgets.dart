import 'package:flutter/material.dart';

import '../../../core/widgets/line_summary.dart';
import '../../../core/widgets/surface_card.dart';
import '../domain/table_check.dart';

class CheckLinesCard extends StatelessWidget {
  const CheckLinesCard({required this.lines, super.key});

  final List<CheckLine> lines;

  @override
  Widget build(BuildContext context) {
    return DividedCard(
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: LineSummary(
              quantity: line.quantity,
              name: line.name,
              details: line.details,
              notes: line.notes,
              totalCents: line.totalCents,
              compact: true,
            ),
          ),
      ],
    );
  }
}

/// Lista e total de uma comanda aberta.
class CheckSummary extends StatelessWidget {
  const CheckSummary({required this.check, super.key});

  final TableCheck check;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CheckLinesCard(lines: check.lines),
        TotalCard(label: 'Total da comanda', totalCents: check.totalCents),
      ],
    );
  }
}
