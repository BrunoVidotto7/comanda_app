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
  test('starts empty', () {
    const draft = OrderDraft();

    expect(draft.isEmpty, isTrue);
    expect(draft.itemCount, 0);
    expect(draft.totalCents, 0);
  });

  test('adds items and amounts considering the quantity', () {
    final draft = const OrderDraft()
        .add(_config('A', 950).withQuantity(2))
        .add(_config('B', 520));

    expect(draft.itemCount, 3);
    expect(draft.totalCents, 2420);
  });

  test('each line gets its own identifier', () {
    final draft = const OrderDraft()
        .add(_config('A', 100))
        .add(_config('A', 100));

    expect(draft.lines[0].id, isNot(draft.lines[1].id));
  });

  test('does not reuse an identifier after removal', () {
    var draft = const OrderDraft()
        .add(_config('A', 100))
        .add(_config('B', 100));
    final removedId = draft.lines[1].id;

    draft = draft.remove(removedId).add(_config('C', 100));

    expect(draft.lines[1].id, isNot(removedId));
  });

  test('replaces the configuration keeping the position', () {
    var draft = const OrderDraft()
        .add(_config('A', 100))
        .add(_config('B', 100));

    draft = draft.replace(draft.lines[0].id, _config('C', 300));

    expect(draft.lines.map((l) => l.configuration.product.name), ['C', 'B']);
  });

  test('changes the quantity of a line', () {
    var draft = const OrderDraft().add(_config('A', 100));

    draft = draft.setQuantity(draft.lines[0].id, 4);

    expect(draft.itemCount, 4);
  });

  test('undoes the removal at the same position', () {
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
