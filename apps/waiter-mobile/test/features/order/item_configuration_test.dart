import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog.dart';
import 'package:waiter_mobile/features/order/domain/item_configuration.dart';

CatalogOption _option(
  String id, {
  int price = 0,
  bool available = true,
  int defaultQuantity = 0,
  int minChoices = 0,
  int maxChoices = 1,
  List<CatalogGroup> nested = const [],
}) => CatalogOption(
  id: id,
  name: id,
  priceCents: price,
  available: available,
  defaultQuantity: defaultQuantity,
  minChoices: minChoices,
  maxChoices: maxChoices,
  nestedGroups: nested,
);

CatalogGroup _group(
  String id,
  List<CatalogOption> options, {
  int min = 0,
  int max = 3,
  ModifierKind kind = ModifierKind.modifier,
  bool combo = false,
}) => CatalogGroup(
  id: id,
  name: id,
  min: min,
  max: max,
  kind: kind,
  isComboChoice: combo,
  options: options,
);

CatalogProduct _product(
  List<CatalogGroup> groups, {
  int price = 950,
  ProductType type = ProductType.item,
}) => CatalogProduct(
  id: 'P',
  type: type,
  name: 'Produto',
  description: null,
  priceCents: price,
  available: true,
  plu: null,
  ageRestriction: null,
  groups: groups,
);

final _lettuce = _option('Alface', defaultQuantity: 1);
final _tomato = _option('Tomate', defaultQuantity: 1);
final _ingredients = _group(
  'ING',
  [_lettuce, _tomato],
  kind: ModifierKind.ingredient,
  max: 2,
);
final _cheese = _option('Queijo', price: 100, maxChoices: 2);
final _bacon = _option('Bacon', price: 150, available: false);
final _bbq = _option('Barbecue');
final _mayo = _option('Maionese');
final _sauces = _group('MOLHO', [_bbq, _mayo], min: 1, max: 1);
final _addSauce = _option('Adicionar molho', nested: [_sauces]);
final _extras = _group('EXTRAS', [_cheese, _bacon, _addSauce]);

const _saucePath = 'EXTRAS/Adicionar molho/MOLHO';

void main() {
  group('initial state', () {
    test('starts with quantity one and the default ingredients kept', () {
      final config = ItemConfiguration.initial(_product([_ingredients]));

      expect(config.quantity, 1);
      expect(config.quantityOf('ING', _lettuce), 1);
      expect(config.quantityOf('ING', _tomato), 1);
    });

    test('does not preselect a sold-out default option', () {
      final soldOut = _option('X', available: false, defaultQuantity: 1);
      final config = ItemConfiguration.initial(
        _product([
          _group('G', [soldOut]),
        ]),
      );

      expect(config.quantityOf('G', soldOut), 0);
    });

    test("respects the option's minimum quantity", () {
      final required = _option('X', minChoices: 2, maxChoices: 3);
      final config = ItemConfiguration.initial(
        _product([
          _group('G', [required]),
        ]),
      );

      expect(config.quantityOf('G', required), 2);
    });
  });

  group('limits', () {
    final product = _product([_extras]);

    test('limits the option quantity to its maximum', () {
      var config = ItemConfiguration.initial(product);
      config = config.setOption('EXTRAS', _extras, _cheese, 2);

      expect(config.quantityOf('EXTRAS', _cheese), 2);
      expect(config.canIncrease('EXTRAS', _extras, _cheese), isFalse);

      config = config.setOption('EXTRAS', _extras, _cheese, 3);
      expect(config.quantityOf('EXTRAS', _cheese), 2);
    });

    test('limits the group total', () {
      final a = _option('A', maxChoices: 5);
      final b = _option('B', maxChoices: 5);
      final group = _group('G', [a, b], max: 3);
      var config = ItemConfiguration.initial(_product([group]));

      config = config.setOption('G', group, a, 2);
      config = config.setOption('G', group, b, 5);

      expect(config.quantityOf('G', b), 1);
      expect(config.canIncrease('G', group, a), isFalse);
    });

    test('does not select a sold-out option', () {
      final config = ItemConfiguration.initial(product)
          .setOption('EXTRAS', _extras, _bacon, 1);

      expect(config.quantityOf('EXTRAS', _bacon), 0);
      expect(config.canIncrease('EXTRAS', _extras, _bacon), isFalse);
    });

    test("does not go below the option's minimum", () {
      final required = _option('X', minChoices: 1, maxChoices: 3);
      final group = _group('G', [required]);
      final config = ItemConfiguration.initial(_product([group]))
          .setOption('G', group, required, 0);

      expect(config.quantityOf('G', required), 1);
    });
  });

  group('single choice', () {
    final small = _option('P', price: 250);
    final large = _option('G', price: 320);
    final sizes = _group(
      'TAM',
      [small, large],
      min: 1,
      max: 1,
      kind: ModifierKind.size,
    );
    final product = _product([sizes], price: 250, type: ProductType.sized);

    test('choosing another option replaces the previous one', () {
      final config = ItemConfiguration.initial(product)
          .setOption('TAM', sizes, small, 1)
          .setOption('TAM', sizes, large, 1);

      expect(config.quantityOf('TAM', small), 0);
      expect(config.quantityOf('TAM', large), 1);
    });

    test('ingredients with maximum one stay independent', () {
      final ingredients = _group(
        'ING',
        [_lettuce, _tomato],
        max: 1,
        kind: ModifierKind.ingredient,
      );
      final config = ItemConfiguration.initial(_product([ingredients]))
          .setOption('ING', ingredients, _lettuce, 0);

      expect(config.quantityOf('ING', _lettuce), 0);
      expect(config.quantityOf('ING', _tomato), 1);
    });
  });

  group('nested groups', () {
    final product = _product([_extras]);

    test('removing the option discards the nested choices', () {
      final config = ItemConfiguration.initial(product)
          .setOption('EXTRAS', _extras, _addSauce, 1)
          .setOption(_saucePath, _sauces, _bbq, 1)
          .setOption('EXTRAS', _extras, _addSauce, 0)
          .setOption('EXTRAS', _extras, _addSauce, 1);

      expect(config.quantityOf(_saucePath, _bbq), 0);
    });

    test('builds the nested group path', () {
      expect(nestedGroupPath('EXTRAS', _addSauce, _sauces), _saucePath);
    });
  });

  group('required groups', () {
    test('does not require a nested group of an unchosen option', () {
      expect(
        ItemConfiguration.initial(_product([_extras])).missingGroups,
        isEmpty,
      );
    });

    test('requires the nested group of the chosen option', () {
      final config = ItemConfiguration.initial(_product([_extras]))
          .setOption('EXTRAS', _extras, _addSauce, 1);

      expect(config.missingGroups, ['MOLHO']);
      expect(
        config.setOption(_saucePath, _sauces, _bbq, 1).missingGroups,
        isEmpty,
      );
    });

    test('requires a group with a minimum', () {
      final group = _group('G', [_option('A')], min: 1, max: 1);

      expect(ItemConfiguration.initial(_product([group])).missingGroups, ['G']);
    });
  });

  group('amounts', () {
    test('adds add-ons and multiplies by the quantity', () {
      final config = ItemConfiguration.initial(_product([_extras]))
          .setOption('EXTRAS', _extras, _cheese, 2)
          .withQuantity(3);

      expect(config.unitCents, 1150);
      expect(config.totalCents, 3450);
    });

    test('for a product with sizes, uses the full size price', () {
      final large = _option('G', price: 320);
      final sizes = _group(
        'TAM',
        [large],
        min: 1,
        max: 1,
        kind: ModifierKind.size,
      );
      final config = ItemConfiguration.initial(
        _product([sizes], price: 250, type: ProductType.sized),
      ).setOption('TAM', sizes, large, 1);

      expect(config.unitCents, 320);
    });

    test('includes the surcharge of a nested option', () {
      final premium = _option('Trufado', price: 300);
      final inner = _group('I', [premium], max: 1);
      final carrier = _option('Molho', nested: [inner]);
      final outer = _group('O', [carrier]);
      final config = ItemConfiguration.initial(_product([outer]))
          .setOption('O', outer, carrier, 1)
          .setOption(nestedGroupPath('O', carrier, inner), inner, premium, 1);

      expect(config.unitCents, 1250);
    });

    test('limits the item quantity between one and twenty', () {
      final config = ItemConfiguration.initial(_product(const []));

      expect(config.withQuantity(0).quantity, 1);
      expect(config.withQuantity(21).quantity, 20);
    });
  });

  group('summary', () {
    test('describes removals, add-ons and sauce', () {
      final config =
          ItemConfiguration.initial(_product([_ingredients, _extras]))
              .setOption('ING', _ingredients, _tomato, 0)
              .setOption('EXTRAS', _extras, _cheese, 1)
              .setOption('EXTRAS', _extras, _addSauce, 1)
              .setOption(_saucePath, _sauces, _bbq, 1);

      expect(config.summary, ['sem Tomate', '+ Queijo', '+ Barbecue']);
    });

    test('shows the add-on quantity', () {
      final config = ItemConfiguration.initial(_product([_extras]))
          .setOption('EXTRAS', _extras, _cheese, 2);

      expect(config.summary, ['+ 2× Queijo']);
    });

    test('shows size and combo choices without a surcharge sign', () {
      final large = _option('Grande', price: 320);
      final sizes = _group(
        'T',
        [large],
        min: 1,
        max: 1,
        kind: ModifierKind.size,
      );
      final side = _option('Batata');
      final combo = _group('C', [side], min: 1, max: 1, combo: true);
      final config = ItemConfiguration.initial(_product([sizes, combo]))
          .setOption('T', sizes, large, 1)
          .setOption('C', combo, side, 1);

      expect(config.summary, ['Grande', 'Batata']);
    });

    test('does not list kept ingredients', () {
      expect(
        ItemConfiguration.initial(_product([_ingredients])).summary,
        isEmpty,
      );
    });
  });

  test('keeps the note without surrounding spaces', () {
    final config = ItemConfiguration.initial(_product(const []))
        .withNotes('  bem passado ');

    expect(config.notes, 'bem passado');
  });
}
