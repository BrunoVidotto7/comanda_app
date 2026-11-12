import 'dart:math' as math;

import '../../../core/money.dart';
import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';
import 'pos_menu_dto.dart';

const _productTypes = {'ITEM', 'SIZED_ITEM', 'COMBO_MEAL'};
const _optionTypes = {'ITEM', 'SIZED_ITEM'};
const _productGroupTypes = {'MODIFIERS', 'COMBO_MAIN', 'COMBO_SIDE'};
const _days = [
  'SUNDAY',
  'MONDAY',
  'TUESDAY',
  'WEDNESDAY',
  'THURSDAY',
  'FRIDAY',
  'SATURDAY',
];
const _notOffered = 0;

typedef _Linked = ({PosEntity entity, Set<String> path});

/// Converte o grafo do contrato na árvore usada pelas telas, para DINEIN.
/// Mantém as mesmas regras de `resolveMenu`, do menu web.
Catalog resolveCatalog(PosMenuDto menu, {required DateTime now}) =>
    _Resolver(menu, now).resolve();

/// Cardápio no formato do contrato, resolvido sob demanda. Usa o relógio do
/// aparelho, que está no restaurante, para os horários.
class PosCatalogMenu implements CatalogMenu {
  const PosCatalogMenu(this._menu);

  final PosMenuDto _menu;

  @override
  Catalog resolveAt(DateTime now) => resolveCatalog(_menu, now: now);
}

class _Resolver {
  _Resolver(PosMenuDto menu, this._now)
    : _root = menu.root,
      _entities = {for (final e in menu.entities) _key(e.type, e.id): e};

  final List<PosLink> _root;
  final Map<String, PosEntity> _entities;
  final DateTime _now;

  static String _key(String type, String id) => '$type:$id';

  Catalog resolve() => Catalog(
    categories: _follow(_root, const {
      'CATEGORY',
    }, const {}).map(_category).nonNulls.toList(),
    looseProducts: _products(_root, const {}),
  );

  List<_Linked> _follow(
    List<PosLink> links,
    Set<String> types,
    Set<String> path,
  ) {
    final result = <_Linked>[];
    for (final link in links) {
      final key = _key(link.type, link.id);
      final entity = _entities[key];
      if (entity == null || !types.contains(link.type) || path.contains(key)) {
        continue;
      }
      result.add((entity: entity, path: {...path, key}));
    }
    return result;
  }

  int _dineInPrice(PosEntity item) =>
      toCents(item.dineInPriceOverride ?? item.price ?? 0);

  List<CatalogOption> _options(List<PosLink> links, Set<String> path) {
    return _follow(links, _optionTypes, path)
        .where((linked) => linked.entity.dineinFlag != _notOffered)
        .map(
          (linked) => CatalogOption(
            id: linked.entity.id,
            name: linked.entity.name,
            priceCents: _dineInPrice(linked.entity),
            available: linked.entity.available ?? true,
            defaultQuantity: linked.entity.defaultQuantity ?? 0,
            minChoices: linked.entity.minChoices ?? 0,
            maxChoices: linked.entity.maxChoices ?? 1,
            nestedGroups: _groups(linked.entity, const {
              'MODIFIERS',
            }, linked.path),
          ),
        )
        .toList();
  }

  static ModifierKind _kind(String? modifierType) => switch (modifierType) {
    'SIZE' => ModifierKind.size,
    'INGR' => ModifierKind.ingredient,
    'SURC' => ModifierKind.surcharge,
    'INGM' => ModifierKind.ingredientModifier,
    _ => ModifierKind.modifier,
  };

  List<CatalogGroup> _groups(
    PosEntity entity,
    Set<String> types,
    Set<String> path,
  ) {
    final groups = <CatalogGroup>[];
    if (entity.type == 'SIZED_ITEM') {
      final sizes = _options(entity.links, path);
      if (sizes.isNotEmpty) {
        groups.add(
          CatalogGroup(
            id: '${entity.id}-sizes',
            name: 'Tamanho',
            min: 1,
            max: 1,
            kind: ModifierKind.size,
            isComboChoice: false,
            options: sizes,
          ),
        );
      }
    }
    for (final linked in _follow(entity.links, types, path)) {
      final options = _options(linked.entity.links, linked.path);
      if (options.isEmpty) continue;
      groups.add(
        CatalogGroup(
          id: linked.entity.id,
          name: linked.entity.name,
          min: linked.entity.min ?? 0,
          max: linked.entity.max ?? 1,
          kind: _kind(linked.entity.modifierType),
          isComboChoice: linked.entity.type != 'MODIFIERS',
          options: options,
        ),
      );
    }
    // Os Models pedem que os grupos de tamanho venham antes dos demais.
    return [
      ...groups.where((g) => g.kind == ModifierKind.size),
      ...groups.where((g) => g.kind != ModifierKind.size),
    ];
  }

  CatalogProduct? _product(_Linked linked) {
    final entity = linked.entity;
    if (entity.dineinFlag == _notOffered) return null;

    final groups = _groups(entity, _productGroupTypes, linked.path);
    final isSized = entity.type == 'SIZED_ITEM';
    final sizes = groups
        .where((g) => g.id == '${entity.id}-sizes')
        .expand((g) => g.options)
        .toList();
    if (isSized && sizes.isEmpty) return null;

    return CatalogProduct(
      id: entity.id,
      type: switch (entity.type) {
        'SIZED_ITEM' => ProductType.sized,
        'COMBO_MEAL' => ProductType.combo,
        _ => ProductType.item,
      },
      name: entity.name,
      description: entity.description,
      priceCents: isSized ? _lowestPrice(sizes) : _dineInPrice(entity),
      available: entity.available ?? true,
      plu: entity.plu,
      ageRestriction: entity.ageRestriction,
      groups: groups,
    );
  }

  int _lowestPrice(List<CatalogOption> sizes) {
    final available = sizes.where((s) => s.available);
    return (available.isNotEmpty ? available : sizes)
        .map((s) => s.priceCents)
        .reduce(math.min);
  }

  List<CatalogProduct> _products(List<PosLink> links, Set<String> path) =>
      _follow(links, _productTypes, path).map(_product).nonNulls.toList();

  CatalogCategory? _category(_Linked linked) {
    final entity = linked.entity;
    if (entity.available == false || !_isScheduledNow(entity)) return null;

    final products = _products(entity.links, linked.path);
    final subcategories = _follow(entity.links, const {
      'CATEGORY',
    }, linked.path).map(_category).nonNulls.toList();
    if (products.isEmpty && subcategories.isEmpty) return null;

    return CatalogCategory(
      id: entity.id,
      name: entity.name,
      products: products,
      subcategories: subcategories,
    );
  }

  bool _isScheduledNow(PosEntity section) =>
      section.availableHours.isEmpty ||
      section.availableHours.any(_isWithinWindow);

  static int _minutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  /// A janela atravessa a meia-noite quando `close` é menor que `open`.
  bool _isWithinWindow(PosSectionHours hours) {
    final day = _days.indexOf(hours.dayOfWeek);
    final today = _now.weekday % 7;
    final yesterday = (today + 6) % 7;
    final current = _now.hour * 60 + _now.minute;
    final start = _minutes(hours.open);
    final end = _minutes(hours.close);

    if (start <= end) return day == today && current >= start && current < end;
    return (day == today && current >= start) ||
        (day == yesterday && current < end);
  }
}
