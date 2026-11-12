import 'order_draft.dart';

/// Numbers from `ISubmitOrderResponse` (MODELS.md, 9.5).
class SubmittedOrder {
  const SubmittedOrder({required this.number, this.customerCheckNumber});

  final String number;
  final String? customerCheckNumber;

  String get displayNumber => customerCheckNumber ?? number;
}

/// Order submission. The real contract does not exist yet: the Models describe
/// the POS integration, not the app's API (see docs/BACKEND_INTEGRATION.md).
abstract interface class OrderRepository {
  Future<SubmittedOrder> submitOrder({
    required String restaurantId,
    required String tableNumber,
    required List<OrderLine> lines,
  });
}
