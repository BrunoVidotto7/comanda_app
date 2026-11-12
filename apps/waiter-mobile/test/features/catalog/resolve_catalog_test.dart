import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/catalog/data/pos_menu_dto.dart';
import 'package:waiter_mobile/features/catalog/data/resolve_catalog.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog.dart';

// Monday, 6 p.m.: within the Bar da Praça Happy Hour.
final _mondayEvening = DateTime(2026, 11, 9, 18);
// Sunday, noon: outside the Happy Hour.
final _sundayNoon = DateTime(2026, 11, 8, 12);

Catalog _load(String restaurant, DateTime now) {
  final json = File('assets/mock/restaurants/$restaurant/menu.json')
      .readAsStringSync();
  return resolveCatalog(
    PosMenuDto.fromJson(jsonDecode(json) as Map<String, dynamic>),
    now: now,
  );
}

Iterable<CatalogCategory> _allCategories(Iterable<CatalogCategory> list) =>
    list.expand((c) => [c, ..._allCategories(c.subcategories)]);

CatalogProduct _product(Catalog catalog, String id) =>
    _allCategories(catalog.categories)
        .expand((c) => c.products)
        .firstWhere((p) => p.id == id);

void main() {
  final chill = _load('chill-burger', _mondayEvening);

  test('keeps the category order defined in root', () {
    expect(chill.categories.map((c) => c.name), [
      'Hambúrgueres',
      'Combos',
      'Bebidas',
    ]);
  });

  test('includes subcategories', () {
    expect(chill.categories.first.subcategories.single.name, 'Vegetarianos');
  });

  test('converts the price to cents and brings the code', () {
    final classic = _product(chill, '1001');
    expect(classic.priceCents, 950);
    expect(classic.plu, '1001');
  });

  test('keeps a sold-out product marked', () {
    expect(_product(chill, '1006').available, isFalse);
  });

  test('resolves removable ingredients with a default quantity', () {
    final ingredients = _product(chill, '1001').groups.first;
    expect(ingredients.kind, ModifierKind.ingredient);
    expect(ingredients.options.first.defaultQuantity, 1);
  });

  test('resolves sauces as a group nested in the add-on', () {
    final extras = _product(chill, '1001').groups[1];
    final sauce = extras.options.firstWhere((o) => o.id == 'X-SAUCE');
    expect(sauce.nestedGroups.single.name, 'Escolha o molho');
    expect(sauce.nestedGroups.single.min, 1);
  });

  test("applies the contract's per-option limit", () {
    final extras = _product(chill, '1001').groups[1];
    expect(extras.options.first.maxChoices, 2);
    expect(extras.options.last.maxChoices, 1);
  });

  test('makes the size a required group and uses the lowest price', () {
    final soda = _product(chill, '2001');
    expect(soda.type, ProductType.sized);
    expect(soda.priceCents, 250);
    expect(soda.groups.first.kind, ModifierKind.size);
    expect(soda.groups.first.min, 1);
    expect(soda.groups.first.options.first.priceCents, 250);
  });

  test('marks the combo choices', () {
    final combo = _product(chill, '3001');
    expect(combo.type, ProductType.combo);
    expect(combo.groups.length, 3);
    expect(combo.groups.every((g) => g.isComboChoice), isTrue);
  });

  test('brings the age restriction', () {
    expect(_product(chill, '2010').ageRestriction, 18);
  });

  test('uses the dine-in price when there is one', () {
    final bar = _load('bar-da-praca', _mondayEvening);
    expect(_product(bar, 'D-02').priceCents, 2000);
  });

  test('hides an unavailable category', () {
    final bar = _load('bar-da-praca', _mondayEvening);
    expect(bar.categories.map((c) => c.name), isNot(contains('Temporada')));
  });

  test('shows the scheduled category only within its hours', () {
    expect(
      _load('bar-da-praca', _mondayEvening).categories.map((c) => c.name),
      contains('Happy Hour'),
    );
    expect(
      _load('bar-da-praca', _sundayNoon).categories.map((c) => c.name),
      isNot(contains('Happy Hour')),
    );
  });

  group('time window', () {
    PosMenuDto menu(String open, String close) => PosMenuDto.fromJson({
      'root': [
        {'id': 'C', 'type': 'CATEGORY'},
      ],
      'entities': [
        {
          'id': 'C',
          'name': 'Madrugada',
          'type': 'CATEGORY',
          'available': true,
          'availableHours': [
            {'dayOfWeek': 'FRIDAY', 'open': open, 'close': close},
          ],
          'links': [
            {'id': 'P', 'type': 'ITEM'},
          ],
        },
        {
          'id': 'P',
          'name': 'Lanche',
          'type': 'ITEM',
          'price': 10,
          'available': true,
          'links': <Object>[],
        },
      ],
    });

    test('crosses midnight when it closes before it opens', () {
      // Saturday, 1 a.m., still in the window that started on Friday.
      final catalog = resolveCatalog(
        menu('22:00', '02:00'),
        now: DateTime(2026, 11, 14, 1),
      );
      expect(catalog.categories, hasLength(1));
    });

    test('ends at the closing time', () {
      final catalog = resolveCatalog(
        menu('18:00', '20:00'),
        now: DateTime(2026, 11, 13, 20),
      );
      expect(catalog.categories, isEmpty);
    });
  });

  test('excludes an item not offered for dine-in', () {
    final catalog = resolveCatalog(
      PosMenuDto.fromJson({
        'root': [
          {'id': 'P', 'type': 'ITEM'},
          {'id': 'Q', 'type': 'ITEM'},
        ],
        'entities': [
          {
            'id': 'P',
            'name': 'Só retirada',
            'type': 'ITEM',
            'price': 10,
            'available': true,
            'dineinFlag': 0,
            'links': <Object>[],
          },
          {
            'id': 'Q',
            'name': 'Na mesa',
            'type': 'ITEM',
            'price': 10,
            'available': true,
            'links': <Object>[],
          },
        ],
      }),
      now: _mondayEvening,
    );
    expect(catalog.looseProducts.map((p) => p.name), ['Na mesa']);
  });

  test('ignores cycles between options and groups', () {
    final catalog = resolveCatalog(
      PosMenuDto.fromJson({
        'root': [
          {'id': 'P', 'type': 'ITEM'},
        ],
        'entities': [
          {
            'id': 'P',
            'name': 'Produto',
            'type': 'ITEM',
            'price': 10,
            'available': true,
            'links': [
              {'id': 'M', 'type': 'MODIFIERS'},
            ],
          },
          {
            'id': 'M',
            'name': 'Grupo',
            'type': 'MODIFIERS',
            'min': 0,
            'max': 1,
            'links': [
              {'id': 'O', 'type': 'ITEM'},
            ],
          },
          {
            'id': 'O',
            'name': 'Opção',
            'type': 'ITEM',
            'price': 0,
            'available': true,
            'links': [
              {'id': 'M', 'type': 'MODIFIERS'},
            ],
          },
        ],
      }),
      now: _mondayEvening,
    );
    expect(
      catalog.looseProducts.single.groups.single.options.single.nestedGroups,
      isEmpty,
    );
  });
}
