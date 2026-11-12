import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class TableKeypad extends StatelessWidget {
  const TableKeypad({
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    super.key,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;

  static const double _gap = 12;

  Widget _digit(String digit) => _Key(
    onTap: () => onDigit(digit),
    background: AppColors.surface,
    child: Text(
      digit,
      style: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
    ),
  );

  Widget _row(List<Widget> keys) => Expanded(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [for (final key in keys) Expanded(child: key)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: _gap,
      children: [
        _row([_digit('1'), _digit('2'), _digit('3')]),
        _row([_digit('4'), _digit('5'), _digit('6')]),
        _row([_digit('7'), _digit('8'), _digit('9')]),
        _row([
          _Key(
            onTap: onClear,
            semanticLabel: 'Limpar número',
            child: const Text(
              'Limpar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          _digit('0'),
          _Key(
            onTap: onBackspace,
            semanticLabel: 'Apagar último dígito',
            child: const Icon(
              Icons.backspace_outlined,
              color: AppColors.ink,
              size: 26,
            ),
          ),
        ]),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.onTap,
    required this.child,
    this.background = AppColors.white,
    this.semanticLabel,
  });

  final VoidCallback onTap;
  final Widget child;
  final Color background;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: semanticLabel != null,
      excludeSemantics: semanticLabel != null,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ),
      ),
    );
  }
}
