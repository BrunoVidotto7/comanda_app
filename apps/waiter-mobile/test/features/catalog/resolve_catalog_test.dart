import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/catalog/data/pos_menu_dto.dart';
import 'package:waiter_mobile/features/catalog/data/resolve_catalog.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog.dart';

// Segunda-feira, 18h: dentro do Happy Hour do Bar da Praça.
final _mondayEvening = DateTime(2026, 11, 9, 18);
// Domingo, 12h: fora do Happy Hour.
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

  test('mantém a ordem das categorias definida em root', () {
    expect(chill.categories.map((c) => c.name), [
      'Hambúrgueres',
      'Combos',
      'Bebidas',
    ]);
  });

  test('inclui subcategorias', () {
    expect(chill.categories.first.subcategories.single.name, 'Vegetarianos');
  });

  test('converte o preço para centavos e traz o código', () {
    final classic = _product(chill, '1001');
    expect(classic.priceCents, 950);
    expect(classic.plu, '1001');
  });

  test('mantém produto esgotado identificado', () {
    expect(_product(chill, '1006').available, isFalse);
  });

  test('resolve ingredientes removíveis com quantidade padrão', () {
    final ingredients = _product(chill, '1001').groups.first;
    expect(ingredients.kind, ModifierKind.ingredient);
    expect(ingredients.options.first.defaultQuantity, 1);
  });

  test('resolve molhos como grupo aninhado do adicional', () {
    final extras = _product(chill, '1001').groups[1];
    final sauce = extras.options.firstWhere((o) => o.id == 'X-SAUCE');
    expect(sauce.nestedGroups.single.name, 'Escolha o molho');
    expect(sauce.nestedGroups.single.min, 1);
  });

  test('aplica o limite por opção do contrato', () {
    final extras = _product(chill, '1001').groups[1];
    expect(extras.options.first.maxChoices, 2);
    expect(extras.options.last.maxChoices, 1);
  });

  test('coloca o tamanho como grupo obrigatório e usa o menor preço', () {
    final soda = _product(chill, '2001');
    expect(soda.type, ProductType.sized);
    expect(soda.priceCents, 250);
    expect(soda.groups.first.kind, ModifierKind.size);
    expect(soda.groups.first.min, 1);
    expect(soda.groups.first.options.first.priceCents, 250);
  });

  test('marca as escolhas de combo', () {
    final combo = _product(chill, '3001');
    expect(combo.type, ProductType.combo);
    expect(combo.groups.length, 3);
    expect(combo.groups.every((g) => g.isComboChoice), isTrue);
  });

  test('traz a restrição de idade', () {
    expect(_product(chill, '2010').ageRestriction, 18);
  });

  test('usa o preço de consumo no local quando existe', () {
    final bar = _load('bar-da-praca', _mondayEvening);
    expect(_product(bar, 'D-02').priceCents, 2000);
  });

  test('oculta categoria indisponível', () {
    final bar = _load('bar-da-praca', _mondayEvening);
    expect(bar.categories.map((c) => c.name), isNot(contains('Temporada')));
  });

  test('mostra a categoria agendada só dentro do horário', () {
    expect(
      _load('bar-da-praca', _mondayEvening).categories.map((c) => c.name),
      contains('Happy Hour'),
    );
    expect(
      _load('bar-da-praca', _sundayNoon).categories.map((c) => c.name),
      isNot(contains('Happy Hour')),
    );
  });

  group('janela de horário', () {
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

    test('atravessa a meia-noite quando fecha antes de abrir', () {
      // Sábado, 1h, ainda na janela iniciada na sexta.
      final catalog = resolveCatalog(
        menu('22:00', '02:00'),
        now: DateTime(2026, 11, 14, 1),
      );
      expect(catalog.categories, hasLength(1));
    });

    test('encerra no horário de fechamento', () {
      final catalog = resolveCatalog(
        menu('18:00', '20:00'),
        now: DateTime(2026, 11, 13, 20),
      );
      expect(catalog.categories, isEmpty);
    });
  });

  test('exclui item não oferecido para consumo no local', () {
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

  test('ignora ciclos entre opções e grupos', () {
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
