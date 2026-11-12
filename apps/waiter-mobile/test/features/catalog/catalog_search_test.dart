import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog_search.dart';
import 'package:waiter_mobile/features/catalog/presentation/catalog_labels.dart';

CatalogProduct _product(
  String id,
  String name, {
  String? plu,
  ProductType type = ProductType.item,
  int price = 1000,
  int? age,
  List<CatalogGroup> groups = const [],
}) => CatalogProduct(
  id: id,
  type: type,
  name: name,
  description: null,
  priceCents: price,
  available: true,
  plu: plu,
  ageRestriction: age,
  groups: groups,
);

final _catalog = Catalog(
  categories: [
    CatalogCategory(
      id: 'A',
      name: 'Hambúrgueres',
      products: [
        _product('1', 'Hambúrguer Clássico', plu: '1001'),
        _product('2', 'Pão de Queijo', plu: '2100'),
      ],
      subcategories: [
        CatalogCategory(
          id: 'B',
          name: 'Vegetarianos',
          products: [_product('3', 'Vegetariano', plu: '1002')],
          subcategories: const [],
        ),
      ],
    ),
  ],
  looseProducts: [_product('4', 'Avulso')],
);

List<String> _names(List<CatalogSection> sections) => [
  for (final section in sections)
    for (final product in section.products) product.name,
];

void main() {
  test('sem busca, lista tudo agrupado na ordem do cardápio', () {
    final sections = searchCatalog(_catalog, '');

    expect(sections.map((s) => s.title), [
      'Hambúrgueres',
      'Vegetarianos',
      null,
    ]);
    expect(_names(sections), hasLength(4));
  });

  test('encontra pelo nome ignorando acentos e maiúsculas', () {
    expect(_names(searchCatalog(_catalog, 'hamburguer')), [
      'Hambúrguer Clássico',
    ]);
    expect(_names(searchCatalog(_catalog, 'PÃO')), ['Pão de Queijo']);
  });

  test('encontra pelo início do código', () {
    expect(_names(searchCatalog(_catalog, '100')), [
      'Hambúrguer Clássico',
      'Vegetariano',
    ]);
  });

  test('não encontra pelo meio do código', () {
    expect(_names(searchCatalog(_catalog, '001')), isEmpty);
  });

  test('remove as seções sem resultado', () {
    expect(searchCatalog(_catalog, '1002').map((s) => s.title), [
      'Vegetarianos',
    ]);
  });

  test('ignora espaços em volta da busca', () {
    expect(_names(searchCatalog(_catalog, '  avulso ')), ['Avulso']);
  });

  group('rótulo de preço', () {
    test('mostra o preço simples', () {
      expect(catalogPriceLabel(_product('1', 'A', price: 950)), 'R\$ 9,50');
    });

    test('avisa a restrição de idade', () {
      expect(
        catalogPriceLabel(_product('1', 'A', price: 520, age: 18)),
        'R\$ 5,20 · maiores de 18',
      );
    });

    test('lista os tamanhos disponíveis', () {
      CatalogOption size(String name, int cents, {bool available = true}) =>
          CatalogOption(
            id: name,
            name: name,
            priceCents: cents,
            available: available,
            defaultQuantity: 0,
            minChoices: 0,
            maxChoices: 1,
            nestedGroups: const [],
          );

      expect(
        catalogPriceLabel(
          _product(
            '1',
            'A',
            type: ProductType.sized,
            groups: [
              CatalogGroup(
                id: 'S',
                name: 'Tamanho',
                min: 1,
                max: 1,
                kind: ModifierKind.size,
                isComboChoice: false,
                options: [
                  size('Pequeno', 250),
                  size('Médio', 280, available: false),
                  size('Grande', 320),
                ],
              ),
            ],
          ),
        ),
        'Pequeno R\$ 2,50 · Grande R\$ 3,20',
      );
    });
  });
}
