import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../auth/domain/access_policy.dart';
import '../../auth/presentation/session_controller.dart';
import '../../checks/domain/table_check.dart';
import '../../checks/presentation/check_providers.dart';
import '../../checks/presentation/check_widgets.dart';
import '../../order/presentation/order_draft_controller.dart';

/// Mesa identificada, com a comanda aberta quando houver.
class TableScreen extends ConsumerWidget {
  const TableScreen({required this.number, super.key});

  final String number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(orderDraftProvider(number));
    final session = ref.watch(sessionProvider);
    final check = ref.watch(tableCheckProvider(number));
    final openCheck = check.value;
    final canClose =
        openCheck != null &&
        session != null &&
        canPerform(session, AppAction.closeCheck);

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
        actions: [
          if (check.hasValue) _StatusBadge(isOpen: openCheck != null),
          const SizedBox(width: 12),
        ],
      ),
      body: check.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => LoadErrorView(
          message: 'Não foi possível carregar a comanda.',
          onRetry: () => ref.invalidate(tableCheckProvider(number)),
        ),
        data: (data) =>
            data == null ? const _EmptyTable() : _CheckDetails(data),
      ),
      bottomNavigationBar: BottomActionBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (canClose)
              OutlinedButton(
                onPressed: () => context.push(AppRoutes.tableClose(number)),
                child: const Text('Fechar comanda'),
              ),
            FilledButton.icon(
              onPressed: () => context.push(AppRoutes.tableItems(number)),
              icon: const Icon(Icons.add),
              label: Text(
                draft.isEmpty
                    ? 'Adicionar itens'
                    : 'Continuar pedido · ${itemCountLabel(draft.itemCount)}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isOpen ? AppColors.openBackground : AppColors.inkSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          isOpen ? 'Comanda aberta' : 'Sem pedidos',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isOpen ? AppColors.openText : AppColors.white,
          ),
        ),
      ),
    );
  }
}

class _CheckDetails extends StatelessWidget {
  const _CheckDetails(this.check);

  final TableCheck check;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CheckLinesCard(lines: check.lines),
        const SizedBox(height: 12),
        CheckTotalCard(totalCents: check.totalCents),
      ],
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
