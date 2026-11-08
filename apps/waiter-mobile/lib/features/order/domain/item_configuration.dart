import 'dart:math' as math;

import '../../catalog/domain/catalog.dart';

/// Limite da interface, vindo do protótipo. Os Models não definem um máximo.
const int maxItemQuantity = 20;

/// Caminho que identifica um grupo aninhado dentro da opção que o abre.
String nestedGroupPath(
  String parentPath,
  CatalogOption option,
  CatalogGroup nested,
) => '$parentPath/${option.id}/${nested.id}';

bool isSingleChoice(CatalogGroup group) =>
    group.max == 1 && group.kind != ModifierKind.ingredient;

typedef _Picks = Map<String, Map<String, int>>;

/// Escolhas feitas em um produto: quantidade, opções e observação.
class ItemConfiguration {
  const ItemConfiguration._(
    this._picks, {
    required this.product,
    required this.quantity,
    required this.notes,
  });

  factory ItemConfiguration.initial(CatalogProduct product) {
    final picks = <String, Map<String, int>>{};
    _applyDefaults(picks, product.groups, (group) => group.id);
    return ItemConfiguration._(picks, product: product, quantity: 1, notes: '');
  }

  final CatalogProduct product;
  final int quantity;
  final String notes;
  final _Picks _picks;

  static void _applyDefaults(
    _Picks picks,
    List<CatalogGroup> groups,
    String Function(CatalogGroup) pathOf,
  ) {
    for (final group in groups) {
      final path = pathOf(group);
      for (final option in group.options.where((o) => o.available)) {
        final initial = math.min(
          math.max(option.defaultQuantity, option.minChoices),
          option.maxChoices,
        );
        if (initial == 0) continue;
        (picks[path] ??= {})[option.id] = initial;
        _applyDefaults(
          picks,
          option.nestedGroups,
          (nested) => nestedGroupPath(path, option, nested),
        );
      }
    }
  }

  ItemConfiguration _copyWith({int? quantity, String? notes, _Picks? picks}) =>
      ItemConfiguration._(
        picks ?? _picks,
        product: product,
        quantity: quantity ?? this.quantity,
        notes: notes ?? this.notes,
      );

  ItemConfiguration withQuantity(int value) =>
      _copyWith(quantity: value.clamp(1, maxItemQuantity));

  ItemConfiguration withNotes(String value) => _copyWith(notes: value.trim());

  int quantityOf(String path, CatalogOption option) =>
      _picks[path]?[option.id] ?? 0;

  int _groupTotal(String path) =>
      _picks[path]?.values.fold<int>(0, (sum, q) => sum + q) ?? 0;

  bool canIncrease(String path, CatalogGroup group, CatalogOption option) {
    final current = quantityOf(path, option);
    if (!option.available || current >= option.maxChoices) return false;
    return isSingleChoice(group) || _groupTotal(path) < group.max;
  }

  ItemConfiguration setOption(
    String path,
    CatalogGroup group,
    CatalogOption option,
    int requested,
  ) {
    final current = quantityOf(path, option);
    if (!option.available && requested > current) return this;

    final picks = {
      for (final entry in _picks.entries) entry.key: {...entry.value},
    };
    final single = isSingleChoice(group);
    if (single && requested > 0) {
      for (final other in group.options.where((o) => o.id != option.id)) {
        _clear(picks, path, other);
      }
    }

    final room = single ? 1 : group.max - (_groupTotal(path) - current);
    final floor = option.available ? option.minChoices : 0;
    final quantity = math.max(
      floor,
      math.min(requested, math.min(option.maxChoices, room)),
    );

    if (quantity == 0) {
      _clear(picks, path, option);
    } else {
      (picks[path] ??= {})[option.id] = quantity;
      if (current == 0) {
        _applyDefaults(
          picks,
          option.nestedGroups,
          (nested) => nestedGroupPath(path, option, nested),
        );
      }
    }
    return _copyWith(picks: picks);
  }

  static void _clear(_Picks picks, String path, CatalogOption option) {
    picks[path]?.remove(option.id);
    if (picks[path]?.isEmpty ?? false) picks.remove(path);
    picks.removeWhere((key, _) => key.startsWith('$path/${option.id}/'));
  }

  /// Nomes dos grupos obrigatórios ainda sem a quantidade mínima.
  List<String> get missingGroups {
    final missing = <String>[];
    void visit(
      List<CatalogGroup> groups,
      String Function(CatalogGroup) pathOf,
    ) {
      for (final group in groups) {
        final path = pathOf(group);
        if (_groupTotal(path) < group.min) missing.add(group.name);
        for (final option in group.options) {
          if (quantityOf(path, option) == 0) continue;
          visit(
            option.nestedGroups,
            (nested) => nestedGroupPath(path, option, nested),
          );
        }
      }
    }

    visit(product.groups, (group) => group.id);
    return missing;
  }

  bool get isComplete => missingGroups.isEmpty;

  int get unitCents {
    int sum(List<CatalogGroup> groups, String Function(CatalogGroup) pathOf) {
      var total = 0;
      for (final group in groups) {
        final path = pathOf(group);
        for (final option in group.options) {
          final picked = quantityOf(path, option);
          if (picked == 0) continue;
          total += picked * option.priceCents;
          total += sum(
            option.nestedGroups,
            (nested) => nestedGroupPath(path, option, nested),
          );
        }
      }
      return total;
    }

    final base = product.type == ProductType.sized ? 0 : product.priceCents;
    return base + sum(product.groups, (group) => group.id);
  }

  int get totalCents => unitCents * quantity;

  /// Descrição curta das escolhas, para a revisão e a cozinha.
  List<String> get summary {
    final lines = <String>[];

    void visit(
      List<CatalogGroup> groups,
      String Function(CatalogGroup) pathOf,
    ) {
      for (final group in groups) {
        final path = pathOf(group);
        for (final option in group.options) {
          final picked = quantityOf(path, option);
          if (group.kind == ModifierKind.ingredient) {
            if (option.defaultQuantity > 0 && picked == 0) {
              lines.add('sem ${option.name}');
            }
            continue;
          }
          if (picked == 0) continue;

          String nestedPath(CatalogGroup nested) =>
              nestedGroupPath(path, option, nested);
          final opensChoice = option.nestedGroups.any(
            (nested) => _groupTotal(nestedPath(nested)) > 0,
          );
          if (option.priceCents > 0 || !opensChoice) {
            lines.add(_label(group, option, picked));
          }
          visit(option.nestedGroups, nestedPath);
        }
      }
    }

    visit(product.groups, (group) => group.id);
    return lines;
  }

  static String _label(CatalogGroup group, CatalogOption option, int picked) {
    if (group.kind == ModifierKind.size || group.isComboChoice) {
      return option.name;
    }
    return picked > 1 ? '+ $picked× ${option.name}' : '+ ${option.name}';
  }
}
