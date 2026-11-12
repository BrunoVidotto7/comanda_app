import 'package:flutter/material.dart';

import '../money.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Order or check line: name, choices, note and amount.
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

  /// Shown before the name, as "2×", when given.
  final int? quantity;

  /// Smaller text, for viewing the check.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final detailStyle = compact
        ? AppText.caption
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
