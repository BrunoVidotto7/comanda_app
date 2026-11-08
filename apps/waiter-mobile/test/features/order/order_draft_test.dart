import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog.dart';
import 'package:waiter_mobile/features/order/domain/item_configuration.dart';
import 'package:waiter_mobile/features/order/domain/order_draft.dart';

ItemConfiguration _config(String name, int cents) => ItemConfiguration.initial(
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
);

void main() {
  test('começa vazio', () {
    const draft = OrderDraft();

    expect(draft.isEmpty, isTrue);
    expect(draft.itemCount, 0);
    expect(draft.totalCents, 0);
  });

  test('soma itens e valores considerando a quantidade', () {
    final draft = const OrderDraft()
        .add(_config('A', 950).withQuantity(2))
        .add(_config('B', 520));

    expect(draft.itemCount, 3);
    expect(draft.totalCents, 2420);
  });

  test('cada linha recebe um identificador próprio', () {
    final draft = const OrderDraft()
        .add(_config('A', 100))
        .add(_config('A', 100));

    expect(draft.lines[0].id, isNot(draft.lines[1].id));
  });

  test('não reaproveita identificador depois de remover', () {
    var draft = const OrderDraft()
        .add(_config('A', 100))
        .add(_config('B', 100));
    final removedId = draft.lines[1].id;

    draft = draft.remove(removedId).add(_config('C', 100));

    expect(draft.lines[1].id, isNot(removedId));
  });

  test('substitui a configuração mantendo a posição', () {
    var draft = const OrderDraft()
        .add(_config('A', 100))
        .add(_config('B', 100));

    draft = draft.replace(draft.lines[0].id, _config('C', 300));

    expect(draft.lines.map((l) => l.configuration.product.name), ['C', 'B']);
  });

  test('altera a quantidade de uma linha', () {
    var draft = const OrderDraft().add(_config('A', 100));

    draft = draft.setQuantity(draft.lines[0].id, 4);

    expect(draft.itemCount, 4);
  });

  test('desfaz a remoção na mesma posição', () {
    var draft = const OrderDraft()
        .add(_config('A', 100))
        .add(_config('B', 100))
        .add(_config('C', 100));
    final line = draft.lines[1];

    draft = draft.remove(line.id).restore(line, 1);

    expect(draft.lines.map((l) => l.id), [
      draft.lines[0].id,
      line.id,
      draft.lines[2].id,
    ]);
    expect(draft.lines[1].configuration.product.name, 'B');
  });
}
