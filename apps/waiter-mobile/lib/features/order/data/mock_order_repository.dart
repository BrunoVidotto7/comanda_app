import '../domain/order_draft.dart';
import '../domain/order_repository.dart';

/// Simula o envio à cozinha, sem nenhuma comunicação externa.
class MockOrderRepository implements OrderRepository {
  MockOrderRepository({this.delay = const Duration(milliseconds: 700)});

  final Duration delay;
  int _nextNumber = 4521;

  @override
  Future<SubmittedOrder> submitOrder({
    required String restaurantId,
    required String tableNumber,
    required List<OrderLine> lines,
  }) async {
    await Future<void>.delayed(delay);
    return SubmittedOrder(number: '${_nextNumber++}');
  }
}
