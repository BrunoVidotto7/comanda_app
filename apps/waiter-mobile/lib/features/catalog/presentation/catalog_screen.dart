import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/sold_out_badge.dart';
import '../../auth/presentation/session_controller.dart';
import '../../order/domain/item_configuration.dart';
import '../../order/presentation/item_screen.dart';
import '../../order/presentation/order_draft_controller.dart';
import '../domain/catalog.dart';
import '../domain/catalog_search.dart';

final catalogProvider = FutureProvider.autoDispose<Catalog>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) throw StateError('Sessão encerrada');
  return ref
      .watch(catalogRepositoryProvider)
      .getCatalog(restaurantId: session.restaurantId);
}, retry: (_, _) => null);

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({required this.tableNumber, super.key});

  final String tableNumber;

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openProduct(CatalogProduct product) async {
    final added = await context.push<bool>(
      AppRoutes.tableItem(widget.tableNumber),
      extra: ItemEditorRequest(
        configuration: ItemConfiguration.initial(product),
      ),
    );
    if (added != true || !mounted) return;

    setState(_search.clear);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} adicionado'),
          duration: const Duration(milliseconds: 1500),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final draft = ref.watch(orderDraftProvider(widget.tableNumber));

    // A confirmação de item adicionado não deve acompanhar o garçom.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) ScaffoldMessenger.of(context).hideCurrentSnackBar();
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.chevron_left, size: 28),
            tooltip: 'Voltar para a mesa',
            onPressed: () => context.pop(),
          ),
          titleSpacing: 0,
          title: Text('Mesa ${widget.tableNumber} · Adicionar itens'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(72),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: _SearchField(
                controller: _search,
                onChanged: () => setState(() {}),
              ),
            ),
          ),
        ),
        body: catalog.when(
          skipLoadingOnRefresh: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              _LoadError(onRetry: () => ref.invalidate(catalogProvider)),
          data: (data) => _ProductList(
            sections: searchCatalog(data, _search.text),
            isSearching: _search.text.trim().isNotEmpty,
            onSelect: _openProduct,
          ),
        ),
        bottomNavigationBar: draft.isEmpty
            ? null
            : BottomActionBar(
                child: _DraftSummaryButton(
                  itemCount: draft.itemCount,
                  totalCents: draft.totalCents,
                  onPressed: () =>
                      context.push(AppRoutes.tableReview(widget.tableNumber)),
                ),
              ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    );
    return TextField(
      key: const Key('catalog-search'),
      controller: controller,
      onChanged: (_) => onChanged(),
      textInputAction: TextInputAction.search,
      autocorrect: false,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.white,
        hintText: 'Nome ou código do prato',
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        prefixIcon: const Icon(Icons.search, color: AppColors.muted),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close, color: AppColors.muted),
                tooltip: 'Limpar busca',
                onPressed: () {
                  controller.clear();
                  onChanged();
                },
              ),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Não foi possível carregar o cardápio.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({
    required this.sections,
    required this.isSearching,
    required this.onSelect,
  });

  final List<CatalogSection> sections;
  final bool isSearching;
  final ValueChanged<CatalogProduct> onSelect;

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            isSearching
                ? 'Nenhum prato com esse nome ou código.'
                : 'Nenhum prato disponível no momento.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: AppColors.muted),
          ),
        ),
      );
    }

    final rows = <Object>[
      for (final section in sections) ...[
        if (section.title != null) section.title!,
        ...section.products,
      ],
    ];

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: rows.length,
      itemBuilder: (context, index) => switch (rows[index]) {
        final String title => _SectionTitle(title),
        final CatalogProduct product => _ProductTile(
          product: product,
          onTap: () => onSelect(product),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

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

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.onTap});

  final CatalogProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = product.available ? AppColors.ink : AppColors.muted;

    return InkWell(
      onTap: product.available ? onTap : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.surface)),
        ),
        child: Row(
          spacing: 12,
          children: [
            if (product.plu != null) _CodeChip(product.plu!),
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
                      color: color,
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
            if (product.available)
              const _AddIndicator()
            else
              const SoldOutBadge(),
          ],
        ),
      ),
    );
  }
}

class _CodeChip extends StatelessWidget {
  const _CodeChip(this.code);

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

class _AddIndicator extends StatelessWidget {
  const _AddIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.add, color: AppColors.white, size: 26),
    );
  }
}

class _DraftSummaryButton extends StatelessWidget {
  const _DraftSummaryButton({
    required this.itemCount,
    required this.totalCents,
    required this.onPressed,
  });

  final int itemCount;
  final int totalCents;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Novo pedido · ${itemCountLabel(itemCount)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.borderStrong,
                      ),
                    ),
                    Text(
                      formatBrl(totalCents),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'Ver resumo',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
