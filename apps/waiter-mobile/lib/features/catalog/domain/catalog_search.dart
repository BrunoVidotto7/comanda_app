import '../../../core/money.dart';
import 'catalog.dart';

class CatalogSection {
  const CatalogSection({required this.title, required this.products});

  /// Nome da categoria, ou `null` para produtos fora de categoria.
  final String? title;
  final List<CatalogProduct> products;
}

const Map<String, String> _accents = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ç': 'c', 'ñ': 'n',
};

String _normalize(String text) => text
    .toLowerCase()
    .split('')
    .map((character) => _accents[character] ?? character)
    .join();

bool _matches(CatalogProduct product, String query) =>
    _normalize(product.name).contains(query) ||
    (product.plu != null && _normalize(product.plu!).startsWith(query));

Iterable<CatalogSection> _sections(CatalogCategory category) sync* {
  yield CatalogSection(title: category.name, products: category.products);
  for (final subcategory in category.subcategories) {
    yield* _sections(subcategory);
  }
}

/// Filtra por nome ou código, mantendo a ordem e o agrupamento do cardápio.
List<CatalogSection> searchCatalog(Catalog catalog, String rawQuery) {
  final query = _normalize(rawQuery.trim());
  return [
        ...catalog.categories.expand(_sections),
        CatalogSection(title: null, products: catalog.looseProducts),
      ]
      .map(
        (section) => CatalogSection(
          title: section.title,
          products: query.isEmpty
              ? section.products
              : section.products.where((p) => _matches(p, query)).toList(),
        ),
      )
      .where((section) => section.products.isNotEmpty)
      .toList();
}

String catalogPriceLabel(CatalogProduct product) {
  final parts = <String>[];
  if (product.type == ProductType.sized) {
    final sizes = product.groups
        .where((group) => group.kind == ModifierKind.size)
        .expand((group) => group.options)
        .where((option) => option.available);
    parts.addAll(sizes.map((s) => '${s.name} ${formatBrl(s.priceCents)}'));
  }
  if (parts.isEmpty) parts.add(formatBrl(product.priceCents));
  if (product.ageRestriction != null) {
    parts.add('maiores de ${product.ageRestriction}');
  }
  return parts.join(' · ');
}

String optionGroupHint(CatalogGroup group) {
  if (group.kind == ModifierKind.ingredient) return 'toque para retirar';
  if (group.min == group.max) return 'escolha ${group.min}';
  return group.min > 0 ? 'de ${group.min} a ${group.max}' : 'até ${group.max}';
}

String optionPriceLabel(CatalogGroup group, CatalogOption option) {
  if (group.kind == ModifierKind.size) return formatBrl(option.priceCents);
  if (option.priceCents == 0) return group.isComboChoice ? 'incluso' : 'grátis';
  return '+ ${formatBrl(option.priceCents)}';
}

/// Restringe o cardápio a uma categoria principal. `null` mantém tudo.
Catalog catalogForCategory(Catalog catalog, String? categoryId) {
  if (categoryId == null) return catalog;
  return Catalog(
    categories: catalog.categories.where((c) => c.id == categoryId).toList(),
    looseProducts: const [],
  );
}
