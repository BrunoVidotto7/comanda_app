import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../core/widgets/sold_out_badge.dart';
import '../../catalog/domain/catalog.dart';
import '../domain/item_configuration.dart';

typedef OptionChanged = void Function(
  String path,
  CatalogGroup group,
  CatalogOption option,
  int quantity,
);

String _groupHint(CatalogGroup group) {
  if (group.kind == ModifierKind.ingredient) return 'toque para retirar';
  if (group.min == group.max) return 'escolha ${group.min}';
  return group.min > 0 ? 'de ${group.min} a ${group.max}' : 'até ${group.max}';
}

String _priceLabel(CatalogGroup group, CatalogOption option) {
  if (group.kind == ModifierKind.size) return formatBrl(option.priceCents);
  if (option.priceCents == 0) return group.isComboChoice ? 'incluso' : 'grátis';
  return '+ ${formatBrl(option.priceCents)}';
}

/// Um grupo de opções, com os grupos aninhados das opções escolhidas.
class OptionGroupSection extends StatelessWidget {
  const OptionGroupSection({
    required this.path,
    required this.group,
    required this.configuration,
    required this.onChanged,
    super.key,
  });

  final String path;
  final CatalogGroup group;
  final ItemConfiguration configuration;
  final OptionChanged onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                group.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              _groupHint(group),
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (group.kind == ModifierKind.ingredient)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final option in group.options)
                _IngredientChip(
                  option: option,
                  kept: configuration.quantityOf(path, option) > 0,
                  onToggle: (kept) =>
                      onChanged(path, group, option, kept ? 1 : 0),
                ),
            ],
          )
        else
          for (final option in group.options) ..._optionRows(option),
      ],
    );
  }

  List<Widget> _optionRows(CatalogOption option) {
    final picked = configuration.quantityOf(path, option);
    return [
      _OptionRow(
        option: option,
        subtitle: _priceLabel(group, option),
        trailing: _trailing(option, picked),
        onTap: _rowTap(option, picked),
      ),
      if (picked > 0)
        for (final nested in option.nestedGroups)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
            child: OptionGroupSection(
              path: nestedGroupPath(path, option, nested),
              group: nested,
              configuration: configuration,
              onChanged: onChanged,
            ),
          ),
    ];
  }

  /// `null` quando tocar na linha não muda nada ou o controle é o contador.
  VoidCallback? _rowTap(CatalogOption option, int picked) {
    if (!option.available) return null;
    if (isSingleChoice(group)) {
      if (picked == 0) return () => onChanged(path, group, option, 1);
      return group.min == 0 ? () => onChanged(path, group, option, 0) : null;
    }
    if (option.maxChoices > 1) return null;
    if (picked > 0) return () => onChanged(path, group, option, 0);
    return configuration.canIncrease(path, group, option)
        ? () => onChanged(path, group, option, 1)
        : null;
  }

  Widget _trailing(CatalogOption option, int picked) {
    if (!option.available) return const SoldOutBadge();
    if (isSingleChoice(group)) {
      return Icon(
        picked > 0 ? Icons.radio_button_checked : Icons.radio_button_off,
        color: picked > 0 ? AppColors.primary : AppColors.outline,
        size: 28,
      );
    }
    if (option.maxChoices > 1) {
      return QuantityStepper(
        value: picked,
        decreaseLabel: 'Menos ${option.name}',
        increaseLabel: 'Mais ${option.name}',
        onDecrease: picked > option.minChoices
            ? () => onChanged(path, group, option, picked - 1)
            : null,
        onIncrease: configuration.canIncrease(path, group, option)
            ? () => onChanged(path, group, option, picked + 1)
            : null,
      );
    }
    final onTap = _rowTap(option, picked);
    return Switch(
      value: picked > 0,
      onChanged: onTap == null ? null : (_) => onTap(),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final CatalogOption option;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor = option.available ? AppColors.ink : AppColors.muted;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.surface)),
        ),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _IngredientChip extends StatelessWidget {
  const _IngredientChip({
    required this.option,
    required this.kept,
    required this.onToggle,
  });

  final CatalogOption option;
  final bool kept;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final label = kept ? option.name : 'sem ${option.name.toLowerCase()}';
    return Semantics(
      toggled: kept,
      child: Material(
        color: kept ? AppColors.primarySoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: kept ? AppColors.primary : AppColors.borderStrong,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: option.available ? () => onToggle(!kept) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52, minWidth: 96),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: kept ? AppColors.primary : AppColors.muted,
                    decoration: kept ? null : TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
