import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/choice_pills.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/sold_out_badge.dart';
import '../domain/catalog.dart';
import '../domain/catalog_search.dart';
import 'catalog_providers.dart';
import 'catalog_widgets.dart';

/// Aba de consulta do cardápio completo, sem lançamento de itens.
class MenuConsultScreen extends ConsumerStatefulWidget {
  const MenuConsultScreen({super.key});

  @override
  ConsumerState<MenuConsultScreen> createState() => _MenuConsultScreenState();
}

class _MenuConsultScreenState extends ConsumerState<MenuConsultScreen> {
  final _search = TextEditingController();
  String? _categoryId;

  /// Guardado pelo id: o cardápio é recriado ao atualizar e a cada minuto.
  String? _expandedId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<PillChoice> _categoryChoices(Catalog? catalog) {
    PillChoice choice(String label, String? id) => PillChoice(
      label: label,
      selected: _categoryId == id,
      onTap: () => setState(() => _categoryId = id),
    );
    return [
      choice('Todos', null),
      for (final category in catalog?.categories ?? const <CatalogCategory>[])
        choice(category.name, category.id),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Cardápio'),
        actions: const [
          Center(
            child: Padding(
              padding: EdgeInsets.only(right: 16),
              child: Text(
                'só consulta',
                style: TextStyle(fontSize: 14, color: AppColors.borderStrong),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(124),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              spacing: 12,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SearchField(
                    fieldKey: const Key('menu-search'),
                    hint: 'Nome ou código do prato',
                    controller: _search,
                    onChanged: () => setState(() {}),
                  ),
                ),
                ChoicePills(choices: _categoryChoices(catalog.value)),
              ],
            ),
          ),
        ),
      ),
      body: catalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => LoadErrorView(
          message: 'Não foi possível carregar o cardápio.',
          onRetry: () => ref.invalidate(catalogMenuProvider),
        ),
        data: (data) => _buildList(data),
      ),
    );
  }

  Widget _buildList(Catalog catalog) {
    final sections = searchCatalog(
      catalogForCategory(catalog, _categoryId),
      _search.text,
    );
    final rows = <Object>[
      for (final section in sections) ...[
        if (section.title != null) section.title!,
        ...section.products,
      ],
    ];

    return RefreshIndicator(
      onRefresh: () => ref.refresh(catalogMenuProvider.future),
      child: rows.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(40),
              children: const [
                Text(
                  'Nenhum prato com esse nome ou código.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: AppColors.muted),
                ),
              ],
            )
          : ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: rows.length,
              itemBuilder: (context, index) => switch (rows[index]) {
                final String title => CatalogSectionTitle(title),
                final CatalogProduct product => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _ProductCard(
                    product: product,
                    expanded: _expandedId == product.id,
                    onToggle: () => setState(() {
                      _expandedId = _expandedId == product.id
                          ? null
                          : product.id;
                    }),
                  ),
                ),
                _ => const SizedBox.shrink(),
              },
            ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.expanded,
    required this.onToggle,
  });

  final CatalogProduct product;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            child: Container(
              constraints: const BoxConstraints(minHeight: 72),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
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
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          catalogPriceLabel(product),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!product.available) const SoldOutBadge(),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) _ProductDetails(product),
        ],
      ),
    );
  }
}

class _ProductDetails extends StatelessWidget {
  const _ProductDetails(this.product);

  final CatalogProduct product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (product.description != null)
            Text(
              product.description!,
              style: const TextStyle(fontSize: 15, color: AppColors.inkSoft),
            ),
          for (final group in product.groups) _GroupLines(group),
        ],
      ),
    );
  }
}

class _GroupLines extends StatelessWidget {
  const _GroupLines(this.group);

  final CatalogGroup group;

  @override
  Widget build(BuildContext context) {
    final isIngredients = group.kind == ModifierKind.ingredient;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(
          isIngredients ? 'Pode retirar' : group.name,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.muted,
          ),
        ),
        for (final option in group.options) ...[
          _OptionLine(
            name: option.name,
            value: isIngredients ? '' : optionPriceLabel(group, option),
            available: option.available,
          ),
          for (final nested in option.nestedGroups)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: _GroupLines(nested),
            ),
        ],
      ],
    );
  }
}

class _OptionLine extends StatelessWidget {
  const _OptionLine({
    required this.name,
    required this.value,
    required this.available,
  });

  final String name;
  final String value;
  final bool available;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Expanded(child: Text(name, style: const TextStyle(fontSize: 15))),
        if (!available)
          const SoldOutBadge()
        else if (value.isNotEmpty)
          Text(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
      ],
    );
  }
}
