import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/back_chevron_button.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/button_spinner.dart';
import '../../../core/widgets/feedback_texts.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../order/presentation/order_draft_controller.dart';
import '../domain/check_repository.dart';
import '../domain/table_check.dart';
import 'check_providers.dart';
import 'check_widgets.dart';
import 'close_check_controller.dart';

/// Conferência do consumo antes de fechar. Não trata pagamento, divisão de
/// conta, descontos ou taxas, que ainda não foram definidos.
class CloseCheckScreen extends ConsumerStatefulWidget {
  const CloseCheckScreen({required this.tableNumber, super.key});

  final String tableNumber;

  @override
  ConsumerState<CloseCheckScreen> createState() => _CloseCheckScreenState();
}

class _CloseCheckScreenState extends ConsumerState<CloseCheckScreen> {
  Future<void> _close() async {
    final messenger = ScaffoldMessenger.of(context);
    final closed = await ref
        .read(closeCheckProvider(widget.tableNumber).notifier)
        .close();
    if (!closed || !mounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text('Comanda da mesa ${widget.tableNumber} fechada'),
        duration: const Duration(seconds: 2),
      ),
    );
    context.go(AppRoutes.openTables);
  }

  @override
  Widget build(BuildContext context) {
    final check = ref.watch(tableCheckProvider(widget.tableNumber));
    final draft = ref.watch(orderDraftProvider(widget.tableNumber));
    final closing = ref.watch(closeCheckProvider(widget.tableNumber));

    return PopScope(
      canPop: !closing.isLoading,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          leading: BackChevronButton(
            tooltip: 'Voltar',
            enabled: !closing.isLoading,
          ),
          titleSpacing: 0,
          title: Text('Fechar comanda · Mesa ${widget.tableNumber}'),
        ),
        body: check.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => LoadErrorView(
            message: 'Não foi possível carregar a comanda.',
            onRetry: () =>
                ref.invalidate(tableCheckProvider(widget.tableNumber)),
          ),
          data: (data) => data == null
              ? const Center(
                  child: EmptyMessage('Esta mesa não tem comanda aberta.'),
                )
              : _buildSummary(data, draft.itemCount),
        ),
        bottomNavigationBar: check.value == null
            ? null
            : _buildConfirmBar(closing),
      ),
    );
  }

  Widget _buildSummary(TableCheck check, int unsentItems) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CheckSummary(check: check),
        const SizedBox(height: 12),
        if (unsentItems > 0) ...[
          _Notice(
            unsentItems == 1
                ? '1 item não enviado será descartado.'
                : '$unsentItems itens não enviados serão descartados.',
          ),
          const SizedBox(height: 12),
        ],
        const _Notice('Esta versão não registra a forma de pagamento.'),
      ],
    );
  }

  Widget _buildConfirmBar(AsyncValue<void> closing) {
    final error = closing.isLoading ? null : closing.error;
    return BottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            InlineErrorText(
              error is CheckNotFoundException
                  ? 'Esta comanda já foi fechada.'
                  : 'Não foi possível fechar a comanda. Tente novamente.',
            ),
            const SizedBox(height: 8),
          ],
          FilledButton(
            onPressed: _close,
            child: closing.isLoading
                ? const ButtonSpinner()
                : const Text('Confirmar fechamento'),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.soldOutBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: const TextStyle(fontSize: 14, color: AppColors.soldOutText),
      ),
    );
  }
}
