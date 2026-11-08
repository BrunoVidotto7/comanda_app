import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/auth/data/mock_users.dart';
import 'package:waiter_mobile/features/catalog/data/pos_menu_dto.dart';
import 'package:waiter_mobile/features/catalog/data/resolve_catalog.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog.dart';
import 'package:waiter_mobile/features/checks/data/mock_checks.dart';
import 'package:waiter_mobile/features/tables/data/mock_tables.dart';

const _restaurants = ['chill-burger', 'bar-da-praca'];
const _validTypes = {
  'CATEGORY',
  'ITEM',
  'SIZED_ITEM',
  'MODIFIERS',
  'COMBO_MEAL',
  'COMBO_MAIN',
  'COMBO_SIDE',
  'IMAGE',
  'TAX',
  'SWAP_SELL',
};
const _groupTypes = {'MODIFIERS', 'COMBO_MAIN', 'COMBO_SIDE'};
const _sellable = {'ITEM', 'SIZED_ITEM', 'COMBO_MEAL'};

Map<String, dynamic> _menuJson(String restaurant) => jsonDecode(
  File('assets/mock/restaurants/$restaurant/menu.json').readAsStringSync(),
) as Map<String, dynamic>;

Catalog _catalog(String restaurant) => resolveCatalog(
  PosMenuDto.fromJson(_menuJson(restaurant)),
  now: DateTime(2026, 11, 9, 18),
);

Iterable<CatalogProduct> _products(Catalog catalog) {
  Iterable<CatalogProduct> visit(CatalogCategory category) => [
    ...category.products,
    ...category.subcategories.expand(visit),
  ];
  return [...catalog.categories.expand(visit), ...catalog.looseProducts];
}

void main() {
  for (final restaurant in _restaurants) {
    group('cardápio mock de $restaurant conforme os Models', () {
      final menu = PosMenuDto.fromJson(_menuJson(restaurant));
      String key(String type, String id) => '$type:$id';
      final keys = menu.entities.map((e) => key(e.type, e.id)).toList();

      test('tipo e id identificam cada entidade uma única vez', () {
        expect(keys.toSet(), hasLength(keys.length));
      });

      test('todos os tipos existem no contrato', () {
        expect(
          menu.entities.map((e) => e.type).toSet().difference(_validTypes),
          isEmpty,
        );
      });

      test('todas as ligações apontam para entidades existentes', () {
        final links = [...menu.root, ...menu.entities.expand((e) => e.links)];
        final known = keys.toSet();
        final broken = links
            .map((l) => key(l.type, l.id))
            .where((k) => !known.contains(k));

        expect(broken, isEmpty);
      });

      test('itens têm preço e disponibilidade', () {
        for (final item in menu.entities.where(
          (e) => _sellable.contains(e.type),
        )) {
          expect(item.price, isNotNull, reason: item.id);
          expect(item.available, isNotNull, reason: item.id);
        }
      });

      test('grupos têm limites válidos e opções', () {
        for (final group in menu.entities.where(
          (e) => _groupTypes.contains(e.type),
        )) {
          expect(group.min, isNotNull, reason: group.id);
          expect(group.max, isNotNull, reason: group.id);
          expect(group.min!, lessThanOrEqualTo(group.max!), reason: group.id);
          expect(group.links, isNotEmpty, reason: group.id);
        }
      });

      test('ingredientes removíveis seguem a regra do tipo INGR', () {
        final byKey = {for (final e in menu.entities) key(e.type, e.id): e};
        final ingredientGroups = menu.entities.where(
          (e) => e.modifierType == 'INGR',
        );
        for (final group in ingredientGroups) {
          for (final link in group.links) {
            final option = byKey[key(link.type, link.id)]!;
            expect(option.defaultQuantity, 1, reason: option.id);
            expect(option.price, 0, reason: option.id);
          }
        }
      });
    });

    test('$restaurant tem mesas mock', () {
      expect(mockTablesByRestaurant[restaurant], isNotEmpty);
    });
  }

  test('contas mock pertencem a restaurantes existentes', () {
    for (final user in mockUsers.values) {
      expect(_restaurants, contains(user.session.restaurantId));
    }
  });

  group('comandas mock', () {
    final seeded = seedMockChecks(DateTime(2026, 11, 9, 18));

    for (final MapEntry(key: restaurant, value: checks) in seeded.entries) {
      test('$restaurant usa mesas e produtos do próprio restaurante', () {
        final catalog = _products(_catalog(restaurant));
        for (final check in checks) {
          expect(
            mockTablesByRestaurant[restaurant],
            contains(check.tableNumber),
          );
          for (final line in check.lines) {
            expect(
              catalog.map((p) => p.name),
              contains(line.name),
              reason: 'mesa ${check.tableNumber}',
            );
          }
        }
      });

      test('$restaurant tem totais iguais à soma das linhas', () {
        for (final check in checks) {
          expect(
            check.lines.fold<int>(0, (sum, l) => sum + l.totalCents),
            check.totalCents,
          );
        }
      });
    }

    test('produtos sem personalização usam o preço do cardápio', () {
      for (final MapEntry(key: restaurant, value: checks) in seeded.entries) {
        final catalog = {
          for (final p in _products(_catalog(restaurant))) p.name: p,
        };
        for (final check in checks) {
          for (final line in check.lines.where((l) => l.details.isEmpty)) {
            expect(
              line.totalCents,
              catalog[line.name]!.priceCents * line.quantity,
              reason: line.name,
            );
          }
        }
      }
    });
  });
}
