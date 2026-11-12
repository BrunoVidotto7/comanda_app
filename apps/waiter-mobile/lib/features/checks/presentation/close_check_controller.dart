import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/presentation/session_controller.dart';
import '../../order/presentation/order_draft_controller.dart';
import 'check_providers.dart';

/// Fechamento da comanda de uma mesa. O estado indica se há um fechamento
/// em andamento e guarda a falha do último.
final closeCheckProvider = NotifierProvider.autoDispose
    .family<CloseCheckController, AsyncValue<void>, String>(
      CloseCheckController.new,
    );

class CloseCheckController extends Notifier<AsyncValue<void>> {
  CloseCheckController(this.tableNumber);

  final String tableNumber;

  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Devolve `true` quando a comanda foi fechada. Descarta o pedido ainda
  /// não enviado da mesa e atualiza as consultas de comandas.
  Future<bool> close() async {
    final session = ref.read(sessionProvider);
    if (state.isLoading || session == null) return false;

    state = const AsyncLoading();
    try {
      await ref
          .read(checkRepositoryProvider)
          .closeCheck(
            restaurantId: session.restaurantId,
            tableNumber: tableNumber,
          );
    } on Exception catch (error, stackTrace) {
      if (ref.mounted) state = AsyncError(error, stackTrace);
      return false;
    }
    if (!ref.mounted) return false;

    ref.read(orderDraftProvider(tableNumber).notifier).clear();
    invalidateChecks(ref, tableNumber);
    state = const AsyncData(null);
    return true;
  }
}
