import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/button_spinner.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../auth/presentation/session_controller.dart';
import '../../order/presentation/order_draft_controller.dart';
import '../domain/check_repository.dart';
import '../domain/table_check.dart';
import 'check_providers.dart';
import 'check_widgets.dart';

/// Conferência do consumo antes de fechar. Não trata pagamento, divisão de
/// conta, descontos ou taxas, que ainda não foram definidos.
class CloseCheckScreen extends ConsumerStatefulWidget {
  const CloseCheckScreen({required this.tableNumber, super.key});

  final String tableNumber;

  @override
  ConsumerState<CloseCheckScreen> createState() => _CloseCheckScreenState();
}

class _CloseCheckScreenState extends ConsumerState<CloseCheckScreen> {
  bool _closing = false;
  String? _error;

  Future<void> _close() async {
    final session = ref.read(sessionProvider);
    if (_closing || session == null) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _closing = true;
      _error = null;
    });
    try {
      await ref
          .read(checkRepositoryProvider)
          .closeCheck(
            restaurantId: session.restaurantId,
            tableNumber: widget.tableNumber,
          );
    } on CheckNotFoundException {
      _showError('Esta comanda já foi fechada.');
      return;
    } on Exception {
      _showError('Não foi possível fechar a comanda. Tente novamente.');
      return;
    }
    if (!mounted) return;

    ref.read(orderDraftProvider(widget.tableNumber).notifier).clear();
    refreshChecks(ref, widget.tableNumber);
    messenger.showSnackBar(
      SnackBar(
        content: Text('Comanda da mesa ${widget.tableNumber} fechada'),
        duration: const Duration(seconds: 2),
      ),
    );
    context.go(AppRoutes.openTables);
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _closing = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final check = ref.watch(tableCheckProvider(widget.tableNumber));
    final draft = ref.watch(orderDraftProvider(widget.tableNumber));

    return PopScope(
      canPop: !_closing,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.chevron_left, size: 28),
            tooltip: 'Voltar',
            onPressed: _closing ? null : () => context.pop(),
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
                  child: Text(
                    'Esta mesa não tem comanda aberta.',
                    style: TextStyle(fontSize: 16, color: AppColors.muted),
                  ),
                )
              : _buildSummary(data, draft.itemCount),
        ),
        bottomNavigationBar: check.value == null ? null : _buildConfirmBar(),
      ),
    );
  }

  Widget _buildSummary(TableCheck check, int unsentItems) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CheckLinesCard(lines: check.lines),
        const SizedBox(height: 12),
        CheckTotalCard(totalCents: check.totalCents),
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

  Widget _buildConfirmBar() {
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
          FilledButton(
            onPressed: _close,
            child: _closing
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
