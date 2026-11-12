import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/presentation/session_controller.dart';
import '../../order/presentation/order_draft_controller.dart';
import 'check_providers.dart';

/// Closing a table's check. The state tells whether a closing is in progress
/// and keeps the last failure.
final closeCheckProvider = NotifierProvider.autoDispose
    .family<CloseCheckController, AsyncValue<void>, String>(
      CloseCheckController.new,
    );

class CloseCheckController extends Notifier<AsyncValue<void>> {
  CloseCheckController(this.tableNumber);

  final String tableNumber;

  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Returns `true` when the check was closed. Discards the table's unsent
  /// order and refreshes the check queries.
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
