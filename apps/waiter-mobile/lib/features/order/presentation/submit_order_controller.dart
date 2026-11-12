import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/presentation/session_controller.dart';
import '../../checks/presentation/check_providers.dart';
import '../domain/order_repository.dart';
import 'order_draft_controller.dart';

/// Resumo exibido na confirmação de um pedido enviado.
class OrderSentSummary {
  const OrderSentSummary({
    required this.order,
    required this.itemCount,
    required this.totalCents,
  });

  final SubmittedOrder order;
  final int itemCount;
  final int totalCents;
}

/// Envio do pedido em montagem de uma mesa. O estado indica se há um envio
/// em andamento e guarda a falha do último.
final submitOrderProvider = NotifierProvider.autoDispose
    .family<SubmitOrderController, AsyncValue<void>, String>(
      SubmitOrderController.new,
    );

class SubmitOrderController extends Notifier<AsyncValue<void>> {
  SubmitOrderController(this.tableNumber);

  final String tableNumber;

  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Devolve o resumo do pedido enviado, ou `null` se nada foi enviado. Em
  /// caso de sucesso, limpa o rascunho e atualiza as consultas de comandas.
  Future<OrderSentSummary?> submit() async {
    final session = ref.read(sessionProvider);
    final draft = ref.read(orderDraftProvider(tableNumber));
    if (state.isLoading || session == null || draft.isEmpty) return null;

    state = const AsyncLoading();
    final SubmittedOrder order;
    try {
      order = await ref
          .read(orderRepositoryProvider)
          .submitOrder(
            restaurantId: session.restaurantId,
            tableNumber: tableNumber,
            lines: draft.lines,
          );
    } on Exception catch (error, stackTrace) {
      if (ref.mounted) state = AsyncError(error, stackTrace);
      return null;
    }
    if (!ref.mounted) return null;

    ref.read(orderDraftProvider(tableNumber).notifier).clear();
    invalidateChecks(ref, tableNumber);
    state = const AsyncData(null);
    return OrderSentSummary(
      order: order,
      itemCount: draft.itemCount,
      totalCents: draft.totalCents,
    );
  }
}
