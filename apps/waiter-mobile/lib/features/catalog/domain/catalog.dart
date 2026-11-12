enum ProductType { item, sized, combo }

enum ModifierKind { modifier, size, ingredient, surcharge, ingredientModifier }

class CatalogOption {
  const CatalogOption({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.available,
    required this.defaultQuantity,
    required this.minChoices,
    required this.maxChoices,
    required this.nestedGroups,
  });

  final String id;
  final String name;

  /// Surcharge when choosing the option. In size groups, it is the full price.
  final int priceCents;
  final bool available;
  final int defaultQuantity;
  final int minChoices;
  final int maxChoices;
  final List<CatalogGroup> nestedGroups;
}

class CatalogGroup {
  const CatalogGroup({
    required this.id,
    required this.name,
    required this.min,
    required this.max,
    required this.kind,
    required this.isComboChoice,
    required this.options,
  });

  final String id;
  final String name;
  final int min;
  final int max;
  final ModifierKind kind;
  final bool isComboChoice;
  final List<CatalogOption> options;
}

class CatalogProduct {
  const CatalogProduct({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.priceCents,
    required this.available,
    required this.plu,
    required this.ageRestriction,
    required this.groups,
  });

  final String id;
  final ProductType type;
  final String name;
  final String? description;

  /// Dine-in price. For a product with sizes, the lowest of them.
  final int priceCents;
  final bool available;

  /// Product code. It is optional in the Models.
  final String? plu;
  final int? ageRestriction;
  final List<CatalogGroup> groups;
}

class CatalogCategory {
  const CatalogCategory({
    required this.id,
    required this.name,
    required this.products,
    required this.subcategories,
  });

  final String id;
  final String name;
  final List<CatalogProduct> products;
  final List<CatalogCategory> subcategories;
}

class Catalog {
  const Catalog({required this.categories, required this.looseProducts});

  final List<CatalogCategory> categories;

  /// Products linked directly in `root`, outside any category.
  final List<CatalogProduct> looseProducts;
}
