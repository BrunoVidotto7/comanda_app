import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Campo de busca claro, usado sobre o cabeçalho escuro.
class SearchField extends StatelessWidget {
  const SearchField({
    required this.fieldKey,
    required this.hint,
    required this.controller,
    required this.onChanged,
    this.keyboardType,
    super.key,
  });

  final Key fieldKey;
  final String hint;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    );
    return TextField(
      key: fieldKey,
      controller: controller,
      onChanged: (_) => onChanged(),
      keyboardType: keyboardType,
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
        hintText: hint,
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
