import 'package:flutter/material.dart';

/// Short status tag, such as "Esgotado" (sold out) or "Comanda aberta" (check
/// open).
class StatusTag extends StatelessWidget {
  const StatusTag({
    required this.label,
    required this.background,
    required this.foreground,
    this.compact = false,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;

  /// Smaller version, to sit next to text on the same line.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(compact ? 10 : 12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: compact ? 12 : 13,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
