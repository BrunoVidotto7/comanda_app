import '../../../core/money.dart';
import '../domain/catalog.dart';

// Textos do cardápio exibidos nas telas.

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
