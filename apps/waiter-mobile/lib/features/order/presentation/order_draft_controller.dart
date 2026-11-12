import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/session_controller.dart';
import '../domain/item_configuration.dart';
import '../domain/order_draft.dart';

/// Order draft per table number, in memory. It is discarded when the user
/// changes, along with the session.
final orderDraftProvider =
    NotifierProvider.family<OrderDraftController, OrderDraft, String>(
      OrderDraftController.new,
    );

class OrderDraftController extends Notifier<OrderDraft> {
  OrderDraftController(this.tableNumber);

  final String tableNumber;

  @override
  OrderDraft build() {
    ref.watch(sessionProvider.select((session) => session?.userId));
    return const OrderDraft();
  }

  void add(ItemConfiguration configuration) => state = state.add(configuration);

  void replace(int lineId, ItemConfiguration configuration) =>
      state = state.replace(lineId, configuration);

  void setQuantity(int lineId, int quantity) =>
      state = state.setQuantity(lineId, quantity);

  void remove(int lineId) => state = state.remove(lineId);

  void restore(OrderLine line, int index) => state = state.restore(line, index);

  void clear() => state = const OrderDraft();
}
