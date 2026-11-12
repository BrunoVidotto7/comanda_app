import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../domain/catalog.dart';
import '../domain/catalog_search.dart';
import 'catalog_labels.dart';

/// Lista do cardápio com o título de cada seção antes dos seus produtos.
class CatalogSectionListView extends StatelessWidget {
  const CatalogSectionListView({
    required this.sections,
    required this.productBuilder,
    required this.padding,
    super.key,
  });

  final List<CatalogSection> sections;
  final Widget Function(BuildContext context, CatalogProduct product)
  productBuilder;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final rows = <Object>[
      for (final section in sections) ...[
        if (section.title != null) section.title!,
        ...section.products,
      ],
    ];

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: padding,
      itemCount: rows.length,
      itemBuilder: (context, index) => switch (rows[index]) {
        final String title => CatalogSectionTitle(title),
        final CatalogProduct product => productBuilder(context, product),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

/// Código, nome e preço do produto, seguidos de [trailing].
class CatalogProductSummary extends StatelessWidget {
  const CatalogProductSummary({
    required this.product,
    required this.trailing,
    this.dimmed = false,
    super.key,
  });

  final CatalogProduct product;
  final List<Widget> trailing;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        if (product.plu != null) CatalogCodeChip(product.plu!),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                product.name,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: dimmed ? AppColors.muted : AppColors.ink,
                ),
              ),
              Text(catalogPriceLabel(product), style: AppText.secondary),
            ],
          ),
        ),
        ...trailing,
      ],
    );
  }
}

class CatalogSectionTitle extends StatelessWidget {
  const CatalogSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.muted,
          ),
        ),
      ),
    );
  }
}

class CatalogCodeChip extends StatelessWidget {
  const CatalogCodeChip(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 52),
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        code,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}
