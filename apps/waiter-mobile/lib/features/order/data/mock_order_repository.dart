import '../../checks/data/mock_check_store.dart';
import '../domain/order_draft.dart';
import '../domain/order_repository.dart';

/// Simulates sending to the kitchen, with no external communication. The order
/// is recorded on the table's mock check.
class MockOrderRepository implements OrderRepository {
  MockOrderRepository({
    required this._store,
    this.delay = const Duration(milliseconds: 700),
  });

  final MockCheckStore _store;
  final Duration delay;
  int _nextNumber = 4521;

  @override
  Future<SubmittedOrder> submitOrder({
    required String restaurantId,
    required String tableNumber,
    required List<OrderLine> lines,
  }) async {
    await Future<void>.delayed(delay);
    final number = '${_nextNumber++}';
    _store.addOrder(restaurantId, tableNumber, number, lines);
    return SubmittedOrder(number: number);
  }
}
