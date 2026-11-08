import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/button_spinner.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/item_configuration.dart';
import '../domain/order_draft.dart';
import 'item_screen.dart';
import 'order_draft_controller.dart';
import 'order_sent_screen.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({required this.tableNumber, super.key});

  final String tableNumber;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  bool _sending = false;
  String? _error;

  OrderDraftController get _controller =>
      ref.read(orderDraftProvider(widget.tableNumber).notifier);

  void _remove(OrderDraft draft, OrderLine line) {
    final index = draft.lines.indexOf(line);
    _controller.remove(line.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${line.configuration.product.name} removido'),
          duration: const Duration(seconds: 4),
          persist: false,
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => _controller.restore(line, index),
          ),
        ),
      );
  }

  void _edit(OrderLine line) {
    context.push(
      AppRoutes.tableItem(widget.tableNumber),
      extra: ItemEditorRequest(
        configuration: line.configuration,
        lineId: line.id,
      ),
    );
  }

  Future<void> _send() async {
    final session = ref.read(sessionProvider);
    final draft = ref.read(orderDraftProvider(widget.tableNumber));
    if (_sending || session == null || draft.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final order = await ref
          .read(orderRepositoryProvider)
          .submitOrder(
            restaurantId: session.restaurantId,
            tableNumber: widget.tableNumber,
            lines: draft.lines,
          );
      if (!mounted) return;
      messenger.clearSnackBars();
      _controller.clear();
      context.go(
        AppRoutes.tableSent(widget.tableNumber),
        extra: OrderSentSummary(
          order: order,
          itemCount: draft.itemCount,
          totalCents: draft.totalCents,
        ),
      );
    } on Exception {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = 'Não foi possível enviar o pedido. Tente novamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(orderDraftProvider(widget.tableNumber));

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.chevron_left, size: 28),
            tooltip: 'Voltar ao cardápio',
            onPressed: _sending ? null : () => context.pop(),
          ),
          titleSpacing: 0,
          title: Text('Mesa ${widget.tableNumber} · Novo pedido'),
        ),
        body: AbsorbPointer(
          absorbing: _sending,
          child: draft.isEmpty
              ? _EmptyReview(onAddItems: () => context.pop())
              : _buildList(draft),
        ),
        bottomNavigationBar: draft.isEmpty ? null : _buildSendBar(),
      ),
    );
  }

  Widget _buildList(OrderDraft draft) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Card(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, line) in draft.lines.indexed)
                _LineTile(
                  line: line,
                  showDivider: index < draft.lines.length - 1,
                  onQuantity: (quantity) =>
                      _controller.setQuantity(line.id, quantity),
                  onEdit: () => _edit(line),
                  onRemove: () => _remove(draft, line),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total do pedido',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    formatBrl(draft.totalCents),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const Text(
                'Soma dos itens, sem impostos ou taxas.',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => context.pop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.ink,
            backgroundColor: AppColors.white,
            minimumSize: const Size.fromHeight(56),
            side: const BorderSide(color: AppColors.ink, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('Adicionar mais itens'),
        ),
      ],
    );
  }

  Widget _buildSendBar() {
    return BottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          FilledButton.icon(
            onPressed: _send,
            icon: _sending ? null : const Icon(Icons.send),
            label: _sending
                ? const ButtonSpinner()
                : const Text('Enviar para a cozinha'),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.padding, required this.child});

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

class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.line,
    required this.showDivider,
    required this.onQuantity,
    required this.onEdit,
    required this.onRemove,
  });

  final OrderLine line;
  final bool showDivider;
  final ValueChanged<int> onQuantity;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final configuration = line.configuration;
    final name = configuration.product.name;
    final summary = configuration.summary;
    final quantity = configuration.quantity;
    const detailStyle = TextStyle(fontSize: 14, color: AppColors.inkSoft);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: AppColors.surface))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (summary.isNotEmpty)
                      Text(summary.join(' · '), style: detailStyle),
                    if (configuration.notes.isNotEmpty)
                      Text(
                        '“${configuration.notes}”',
                        style: detailStyle.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                formatBrl(configuration.totalCents),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              QuantityStepper(
                value: quantity,
                decreaseLabel: 'Menos $name',
                increaseLabel: 'Mais $name',
                onDecrease: quantity > 1
                    ? () => onQuantity(quantity - 1)
                    : null,
                onIncrease: quantity < maxItemQuantity
                    ? () => onQuantity(quantity + 1)
                    : null,
              ),
              _LineAction(
                label: 'Editar',
                color: AppColors.ink,
                onPressed: onEdit,
              ),
              _LineAction(
                label: 'Remover',
                color: AppColors.primary,
                onPressed: onRemove,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineAction extends StatelessWidget {
  const _LineAction({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        side: const BorderSide(color: AppColors.borderStrong),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }
}

class _EmptyReview extends StatelessWidget {
  const _EmptyReview({required this.onAddItems});

  final VoidCallback onAddItems;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Nenhum item no pedido',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onAddItems,
              child: const Text('Voltar ao cardápio'),
            ),
          ],
        ),
      ),
    );
  }
}
