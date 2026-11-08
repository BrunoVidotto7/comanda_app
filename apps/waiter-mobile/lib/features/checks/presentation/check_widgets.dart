import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/widgets/surface_card.dart';
import '../domain/table_check.dart';

class CheckLinesCard extends StatelessWidget {
  const CheckLinesCard({required this.lines, super.key});

  final List<CheckLine> lines;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, line) in lines.indexed)
            _CheckLineTile(line: line, showDivider: index < lines.length - 1),
        ],
      ),
    );
  }
}

class _CheckLineTile extends StatelessWidget {
  const _CheckLineTile({required this.line, required this.showDivider});

  final CheckLine line;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    const detailStyle = TextStyle(fontSize: 13, color: AppColors.muted);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: AppColors.surface))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            '${line.quantity}×',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  line.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (line.details.isNotEmpty)
                  Text(line.details.join(' · '), style: detailStyle),
                if (line.notes.isNotEmpty)
                  Text(
                    '“${line.notes}”',
                    style: detailStyle.copyWith(fontStyle: FontStyle.italic),
                  ),
              ],
            ),
          ),
          Text(
            formatBrl(line.totalCents),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class CheckTotalCard extends StatelessWidget {
  const CheckTotalCard({required this.totalCents, super.key});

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
              const Expanded(child: Text('Total da comanda', style: style)),
              Text(formatBrl(totalCents), style: style),
            ],
          ),
          const Text(
            'Soma dos itens, sem impostos ou taxas.',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
