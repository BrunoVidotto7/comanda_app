import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog_search.dart';
import 'package:waiter_mobile/features/catalog/presentation/catalog_labels.dart';

CatalogGroup _group({
  int min = 0,
  int max = 3,
  ModifierKind kind = ModifierKind.modifier,
  bool combo = false,
}) => CatalogGroup(
  id: 'G',
  name: 'G',
  min: min,
  max: max,
  kind: kind,
  isComboChoice: combo,
  options: const [],
);

CatalogOption _option(int cents) => CatalogOption(
  id: 'O',
  name: 'O',
  priceCents: cents,
  available: true,
  defaultQuantity: 0,
  minChoices: 0,
  maxChoices: 1,
  nestedGroups: const [],
);

void main() {
  test('describes the group limit', () {
    expect(optionGroupHint(_group()), 'até 3');
    expect(optionGroupHint(_group(min: 1, max: 1)), 'escolha 1');
    expect(optionGroupHint(_group(min: 1, max: 2)), 'de 1 a 2');
    expect(
      optionGroupHint(_group(kind: ModifierKind.ingredient)),
      'toque para retirar',
    );
  });

  test('describes the option price according to the group', () {
    expect(optionPriceLabel(_group(), _option(100)), '+ R\$ 1,00');
    expect(optionPriceLabel(_group(), _option(0)), 'grátis');
    expect(optionPriceLabel(_group(combo: true), _option(0)), 'incluso');
    expect(
      optionPriceLabel(_group(kind: ModifierKind.size), _option(250)),
      'R\$ 2,50',
    );
  });

  test('restricts the menu to one category', () {
    const catalog = Catalog(
      categories: [
        CatalogCategory(id: 'A', name: 'A', products: [], subcategories: []),
        CatalogCategory(id: 'B', name: 'B', products: [], subcategories: []),
      ],
      looseProducts: [],
    );

    expect(catalogForCategory(catalog, 'B').categories.map((c) => c.id), ['B']);
    expect(catalogForCategory(catalog, null).categories, hasLength(2));
  });
}
