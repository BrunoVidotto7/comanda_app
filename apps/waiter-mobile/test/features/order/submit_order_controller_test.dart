import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/app/providers.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_store.dart';
import 'package:waiter_mobile/features/order/data/mock_order_repository.dart';
import 'package:waiter_mobile/features/order/domain/order_draft.dart';
import 'package:waiter_mobile/features/order/domain/order_repository.dart';
import 'package:waiter_mobile/features/order/presentation/order_draft_controller.dart';
import 'package:waiter_mobile/features/order/presentation/submit_order_controller.dart';

import '../../helpers/provider_harness.dart';

class _ControlledOrders implements OrderRepository {
  Completer<SubmittedOrder> completer = Completer();
  int calls = 0;

  @override
  Future<SubmittedOrder> submitOrder({
    required String restaurantId,
    required String tableNumber,
    required List<OrderLine> lines,
  }) {
    calls++;
    return completer.future;
  }
}

void main() {
  const table = '12';

  test('submits the draft, clears the table and returns the summary', () async {
    final store = MockCheckStore();
    final container = await signedInContainer([
      orderRepositoryProvider.overrideWithValue(
        MockOrderRepository(store: store, delay: Duration.zero),
      ),
    ]);
    container.listen(submitOrderProvider(table), (_, _) {});
    container
        .read(orderDraftProvider(table).notifier)
        .add(simpleItem(priceCents: 1050, quantity: 2));

    final summary = await container
        .read(submitOrderProvider(table).notifier)
        .submit();

    expect(summary, isNotNull);
    expect(summary!.itemCount, 2);
    expect(summary.totalCents, 2100);
    expect(container.read(orderDraftProvider(table)).isEmpty, isTrue);
    expect(store.check('chill-burger', table)?.totalCents, 2100);
    expect(container.read(submitOrderProvider(table)).hasError, isFalse);
  });

  test('does not submit an empty draft', () async {
    final orders = _ControlledOrders();
    final container = await signedInContainer([
      orderRepositoryProvider.overrideWithValue(orders),
    ]);
    container.listen(submitOrderProvider(table), (_, _) {});

    final summary = await container
        .read(submitOrderProvider(table).notifier)
        .submit();

    expect(summary, isNull);
    expect(orders.calls, 0);
  });

  test(
    'ignores a second submission while the first has not finished',
    () async {
      final orders = _ControlledOrders();
      final container = await signedInContainer([
        orderRepositoryProvider.overrideWithValue(orders),
      ]);
      container.listen(submitOrderProvider(table), (_, _) {});
      container.read(orderDraftProvider(table).notifier).add(simpleItem());
      final controller = container.read(submitOrderProvider(table).notifier);

      final first = controller.submit();
      expect(container.read(submitOrderProvider(table)).isLoading, isTrue);
      expect(await controller.submit(), isNull);

      orders.completer.complete(const SubmittedOrder(number: '1'));
      expect(await first, isNotNull);
      expect(orders.calls, 1);
    },
  );

  test('on failure, keeps the error and the draft', () async {
    final orders = _ControlledOrders();
    final container = await signedInContainer([
      orderRepositoryProvider.overrideWithValue(orders),
    ]);
    container.listen(submitOrderProvider(table), (_, _) {});
    container.read(orderDraftProvider(table).notifier).add(simpleItem());

    orders.completer.completeError(Exception('sem conexão'));
    final summary = await container
        .read(submitOrderProvider(table).notifier)
        .submit();

    expect(summary, isNull);
    expect(container.read(submitOrderProvider(table)).hasError, isTrue);
    expect(container.read(orderDraftProvider(table)).itemCount, 1);
  });
}
