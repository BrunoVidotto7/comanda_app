import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../catalog/domain/catalog.dart';
import '../../catalog/domain/catalog_search.dart';
import '../domain/item_configuration.dart';
import 'option_group_section.dart';
import 'order_draft_controller.dart';

/// Abre a personalização de um produto novo, ou de uma linha do pedido
/// quando [lineId] é informado.
class ItemEditorRequest {
  const ItemEditorRequest({required this.configuration, this.lineId});

  final ItemConfiguration configuration;
  final int? lineId;
}

class ItemScreen extends ConsumerStatefulWidget {
  const ItemScreen({
    required this.tableNumber,
    required this.request,
    super.key,
  });

  final String tableNumber;
  final ItemEditorRequest request;

  @override
  ConsumerState<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends ConsumerState<ItemScreen> {
  late ItemConfiguration _configuration = widget.request.configuration;
  late final TextEditingController _notes = TextEditingController(
    text: widget.request.configuration.notes,
  );

  bool get _isEditing => widget.request.lineId != null;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _setOption(
    String path,
    CatalogGroup group,
    CatalogOption option,
    int quantity,
  ) {
    setState(() {
      _configuration = _configuration.setOption(path, group, option, quantity);
    });
  }

  void _setQuantity(int quantity) {
    setState(() => _configuration = _configuration.withQuantity(quantity));
  }

  void _submit() {
    final configuration = _configuration.withNotes(_notes.text);
    final draft = ref.read(orderDraftProvider(widget.tableNumber).notifier);
    final lineId = widget.request.lineId;
    if (lineId == null) {
      draft.add(configuration);
    } else {
      draft.replace(lineId, configuration);
    }
    context.pop(true);
  }

  String get _submitLabel {
    final missing = _configuration.missingGroups;
    if (missing.isNotEmpty) return 'Falta: ${missing.first}';
    final total = formatBrl(_configuration.totalCents);
    return _isEditing
        ? 'Salvar alterações · $total'
        : 'Adicionar ${_configuration.quantity} ao pedido · $total';
  }

  @override
  Widget build(BuildContext context) {
    final product = _configuration.product;
    final quantity = _configuration.quantity;
    final subtitle = [
      if (product.plu != null) 'Código ${product.plu}',
      catalogPriceLabel(product),
    ].join(' · ');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 28),
          tooltip: 'Voltar',
          onPressed: () => context.pop(),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.borderStrong,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Quantidade',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              QuantityStepper(
                value: quantity,
                buttonSize: 52,
                emphasizeIncrease: true,
                decreaseLabel: 'Diminuir quantidade',
                increaseLabel: 'Aumentar quantidade',
                onDecrease: quantity > 1
                    ? () => _setQuantity(quantity - 1)
                    : null,
                onIncrease: quantity < maxItemQuantity
                    ? () => _setQuantity(quantity + 1)
                    : null,
              ),
            ],
          ),
          for (final group in product.groups) ...[
            const SizedBox(height: 20),
            OptionGroupSection(
              path: group.id,
              group: group,
              configuration: _configuration,
              onChanged: _setOption,
            ),
          ],
          const SizedBox(height: 24),
          TextField(
            key: const Key('item-notes'),
            controller: _notes,
            minLines: 2,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            decoration: const InputDecoration(
              labelText: 'Observação',
              hintText: 'Ex.: bem passado, cortar ao meio',
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton(
          key: const Key('item-submit'),
          onPressed: _configuration.isComplete ? _submit : null,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(_submitLabel)),
        ),
      ),
    );
  }
}
