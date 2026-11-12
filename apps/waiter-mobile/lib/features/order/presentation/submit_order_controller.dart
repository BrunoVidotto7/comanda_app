import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/presentation/session_controller.dart';
import '../../checks/presentation/check_providers.dart';
import '../domain/order_repository.dart';
import 'order_draft_controller.dart';

/// Summary shown on the confirmation of a submitted order.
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

/// Submission of a table's order draft. The state tells whether a submission is
/// in progress and keeps the last failure.
final submitOrderProvider = NotifierProvider.autoDispose
    .family<SubmitOrderController, AsyncValue<void>, String>(
      SubmitOrderController.new,
    );

class SubmitOrderController extends Notifier<AsyncValue<void>> {
  SubmitOrderController(this.tableNumber);

  final String tableNumber;

  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Returns the summary of the submitted order, or `null` if nothing was sent.
  /// On success, clears the draft and refreshes the check queries.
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
