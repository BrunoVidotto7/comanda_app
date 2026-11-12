import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../money.dart';

/// Linha de pedido ou de comanda: nome, escolhas, observação e valor.
class LineSummary extends StatelessWidget {
  const LineSummary({
    required this.name,
    required this.details,
    required this.notes,
    required this.totalCents,
    this.quantity,
    this.compact = false,
    super.key,
  });

  final String name;
  final List<String> details;
  final String notes;
  final int totalCents;

  /// Exibida antes do nome, como "2×", quando informada.
  final int? quantity;

  /// Textos menores, para a consulta da comanda.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final detailStyle = compact
        ? const TextStyle(fontSize: 13, color: AppColors.muted)
        : const TextStyle(fontSize: 14, color: AppColors.inkSoft);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        if (quantity != null)
          Text(
            '$quantity×',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: compact ? 2 : 3,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: compact ? 16 : 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (details.isNotEmpty)
                Text(details.join(' · '), style: detailStyle),
              if (notes.isNotEmpty)
                Text(
                  '“$notes”',
                  style: detailStyle.copyWith(fontStyle: FontStyle.italic),
                ),
            ],
          ),
        ),
        Text(
          formatBrl(totalCents),
          style: TextStyle(
            fontSize: compact ? 15 : 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
