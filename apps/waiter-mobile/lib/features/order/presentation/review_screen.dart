import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/back_chevron_button.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/button_spinner.dart';
import '../../../core/widgets/feedback_texts.dart';
import '../../../core/widgets/line_summary.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../core/widgets/surface_card.dart';
import '../../auth/presentation/session_controller.dart';
import '../../checks/presentation/check_providers.dart';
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
      refreshChecks(ref, widget.tableNumber);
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
          leading: BackChevronButton(
            tooltip: 'Voltar ao cardápio',
            enabled: !_sending,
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
        DividedCard(
          children: [
            for (final line in draft.lines)
              _LineTile(
                line: line,
                onQuantity: (quantity) =>
                    _controller.setQuantity(line.id, quantity),
                onEdit: () => _edit(line),
                onRemove: () => _remove(draft, line),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TotalCard(label: 'Total do pedido', totalCents: draft.totalCents),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => context.pop(),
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
            InlineErrorText(_error!),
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

class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.line,
    required this.onQuantity,
    required this.onEdit,
    required this.onRemove,
  });

  final OrderLine line;
  final ValueChanged<int> onQuantity;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final configuration = line.configuration;
    final name = configuration.product.name;
    final quantity = configuration.quantity;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          LineSummary(
            name: name,
            details: configuration.summary,
            notes: configuration.notes,
            totalCents: configuration.totalCents,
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
