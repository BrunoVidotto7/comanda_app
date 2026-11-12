import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../core/labels.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/back_chevron_button.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/status_tag.dart';
import '../../auth/domain/access_policy.dart';
import '../../auth/presentation/session_controller.dart';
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
        leading: const BackChevronButton(tooltip: 'Trocar de mesa'),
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
        data: (data) => data == null
            ? const _EmptyTable()
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [CheckSummary(check: data)],
              ),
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
      child: StatusTag(
        label: isOpen ? 'Comanda aberta' : 'Sem pedidos',
        background: isOpen ? AppColors.openBackground : AppColors.inkSoft,
        foreground: isOpen ? AppColors.openText : AppColors.white,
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
