import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_store.dart';
import 'package:waiter_mobile/features/order/data/mock_order_repository.dart';
import 'package:waiter_mobile/features/order/domain/order_repository.dart';

void main() {
  test('returns a different order number for each submission', () async {
    final repository = MockOrderRepository(
      store: MockCheckStore(),
      delay: Duration.zero,
    );

    final first = await repository.submitOrder(
      restaurantId: 'chill-burger',
      tableNumber: '12',
      lines: const [],
    );
    final second = await repository.submitOrder(
      restaurantId: 'chill-burger',
      tableNumber: '12',
      lines: const [],
    );

    expect(first.displayNumber, isNot(second.displayNumber));
  });

  test('prefers the short order number, as the Models indicate', () {
    expect(
      const SubmittedOrder(
        number: '4521/8890',
        customerCheckNumber: '4521',
      ).displayNumber,
      '4521',
    );
    expect(const SubmittedOrder(number: '4521').displayNumber, '4521');
  });
}
