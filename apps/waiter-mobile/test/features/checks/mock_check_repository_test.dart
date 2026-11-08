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

  test(
    'traz as comandas abertas do restaurante, de todas as origens',
    () async {
      final open = await checks.getOpenChecks(restaurantId: _restaurant);

      expect(open.map((c) => c.tableNumber), containsAll(['3', '15', '9']));
      expect(open.any((c) => c.openedByPos), isTrue);
      expect(open.any((c) => !c.openedByPos), isTrue);
    },
  );

  test('mantém as comandas isoladas por restaurante', () async {
    final open = await checks.getOpenChecks(restaurantId: 'bar-da-praca');

    expect(open.map((c) => c.tableNumber), ['5']);
  });

  test('o total da comanda inicial é a soma das linhas', () async {
    final open = await checks.getOpenChecks(restaurantId: _restaurant);

    for (final check in open) {
      expect(
        check.lines.fold<int>(0, (sum, line) => sum + line.totalCents),
        check.totalCents,
      );
    }
  });

  test('mesa sem comanda devolve vazio', () async {
    expect(
      await checks.getCheck(restaurantId: _restaurant, tableNumber: '12'),
      isNull,
    );
  });

  test('o envio do pedido abre a comanda da mesa', () async {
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

  test('novo pedido entra na mesma comanda, em lista única', () async {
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

  test('fechar remove a comanda das abertas', () async {
    await checks.closeCheck(restaurantId: _restaurant, tableNumber: '3');

    final open = await checks.getOpenChecks(restaurantId: _restaurant);
    expect(open.map((c) => c.tableNumber), isNot(contains('3')));
  });

  test('fechar comanda inexistente informa o erro', () {
    expect(
      checks.closeCheck(restaurantId: _restaurant, tableNumber: '12'),
      throwsA(isA<CheckNotFoundException>()),
    );
  });
}
