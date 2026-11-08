import 'order_draft.dart';

/// Números de `ISubmitOrderResponse` (MODELS.md, 9.5).
class SubmittedOrder {
  const SubmittedOrder({required this.number, this.customerCheckNumber});

  final String number;
  final String? customerCheckNumber;

  String get displayNumber => customerCheckNumber ?? number;
}

/// Envio do pedido. O contrato real ainda não existe: os Models descrevem a
/// integração com o POS, não a API do app (ver docs/BACKEND_INTEGRATION.md).
abstract interface class OrderRepository {
  Future<SubmittedOrder> submitOrder({
    required String restaurantId,
    required String tableNumber,
    required List<OrderLine> lines,
  });
}
