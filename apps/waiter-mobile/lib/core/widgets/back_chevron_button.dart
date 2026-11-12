import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Voltar do cabeçalho escuro. Fica desativado durante um envio.
class BackChevronButton extends StatelessWidget {
  const BackChevronButton({
    required this.tooltip,
    this.enabled = true,
    super.key,
  });

  final String tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.chevron_left, size: 28),
      tooltip: tooltip,
      onPressed: enabled ? () => context.pop() : null,
    );
  }
}
