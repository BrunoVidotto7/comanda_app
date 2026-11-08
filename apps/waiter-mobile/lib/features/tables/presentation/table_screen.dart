import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../order/presentation/order_draft_controller.dart';

/// Mesa identificada. Pedidos já enviados só aparecem aqui a partir da
/// etapa 4C, junto com a consulta de comandas.
class TableScreen extends ConsumerWidget {
  const TableScreen({required this.number, super.key});

  final String number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(orderDraftProvider(number));

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 28),
          tooltip: 'Trocar de mesa',
          onPressed: () => context.pop(),
        ),
        titleSpacing: 0,
        title: Text('Mesa $number'),
        actions: const [_StatusBadge(), SizedBox(width: 12)],
      ),
      body: const _EmptyTable(),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton.icon(
          onPressed: () => context.push(AppRoutes.tableItems(number)),
          icon: const Icon(Icons.add),
          label: Text(
            draft.isEmpty
                ? 'Adicionar itens'
                : 'Continuar pedido · ${itemCountLabel(draft.itemCount)}',
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.inkSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'Sem pedidos',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}

class _EmptyTable extends StatelessWidget {
  const _EmptyTable();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 44,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nenhum pedido nesta mesa',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Adicione os itens do primeiro pedido.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}
