import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_store.dart';
import 'package:waiter_mobile/features/checks/domain/check_repository.dart';
import 'package:waiter_mobile/features/order/data/mock_order_repository.dart';
import 'package:waiter_mobile/features/order/domain/item_configuration.dart';
import 'package:waiter_mobile/features/order/domain/order_draft.dart';

const _restaurant = 'chill-burger';

List<OrderLine> _lines(String name, int cents, {int quantity = 1}) =>
    const OrderDraft()
        .add(
          ItemConfiguration.initial(
            CatalogProduct(
              id: name,
              type: ProductType.item,
              name: name,
              description: null,
              priceCents: cents,
              available: true,
              plu: null,
              ageRestriction: null,
              groups: const [],
            ),
          ).withQuantity(quantity).withNotes('Sem pressa'),
        )
        .lines;

void main() {
  late MockCheckStore store;
  late MockCheckRepository checks;
  late MockOrderRepository orders;

  setUp(() {
    store = MockCheckStore(clock: () => DateTime(2026, 11, 9, 18));
    checks = MockCheckRepository(store: store, delay: Duration.zero);
    orders = MockOrderRepository(store: store, delay: Duration.zero);
  });

  Future<void> send(String table, List<OrderLine> lines) => orders.submitOrder(
    restaurantId: _restaurant,
    tableNumber: table,
    lines: lines,
  );

  test("brings the restaurant's open checks, from every origin", () async {
    final open = await checks.getOpenChecks(restaurantId: _restaurant);

    expect(open.map((c) => c.tableNumber), containsAll(['3', '15', '9']));
    expect(open.any((c) => c.openedByPos), isTrue);
    expect(open.any((c) => !c.openedByPos), isTrue);
  });

  test('keeps the checks isolated per restaurant', () async {
    final open = await checks.getOpenChecks(restaurantId: 'bar-da-praca');

    expect(open.map((c) => c.tableNumber), ['5']);
  });

  test('the initial check total is the sum of the lines', () async {
    final open = await checks.getOpenChecks(restaurantId: _restaurant);

    for (final check in open) {
      expect(
        check.lines.fold<int>(0, (sum, line) => sum + line.totalCents),
        check.totalCents,
      );
    }
  });

  test('a table without a check returns empty', () async {
    expect(
      await checks.getCheck(restaurantId: _restaurant, tableNumber: '12'),
      isNull,
    );
  });

  test("submitting the order opens the table's check", () async {
    await send('12', _lines('Chope', 520, quantity: 2));

    final check = await checks.getCheck(
      restaurantId: _restaurant,
      tableNumber: '12',
    );

    expect(check!.openedByPos, isFalse);
    expect(check.totalCents, 1040);
    expect(check.lines.single.name, 'Chope');
    expect(check.lines.single.quantity, 2);
    expect(check.lines.single.notes, 'Sem pressa');
    expect(check.openedAt, DateTime(2026, 11, 9, 18));
  });

  test('a new order goes into the same check, in a single list', () async {
    await send('12', _lines('Chope', 520));
    final first = await checks.getCheck(
      restaurantId: _restaurant,
      tableNumber: '12',
    );

    await send('12', _lines('Água', 300));
    final second = await checks.getCheck(
      restaurantId: _restaurant,
      tableNumber: '12',
    );

    expect(second!.number, first!.number);
    expect(second.lines.map((l) => l.name), ['Chope', 'Água']);
    expect(second.totalCents, 820);
  });

  test('closing removes the check from the open ones', () async {
    await checks.closeCheck(restaurantId: _restaurant, tableNumber: '3');

    final open = await checks.getOpenChecks(restaurantId: _restaurant);
    expect(open.map((c) => c.tableNumber), isNot(contains('3')));
  });

  test('closing a nonexistent check reports the error', () {
    expect(
      checks.closeCheck(restaurantId: _restaurant, tableNumber: '12'),
      throwsA(isA<CheckNotFoundException>()),
    );
  });
}
