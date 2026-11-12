import 'package:flutter/material.dart';

import 'choice_pills.dart';

/// Search and filters below the title, at the bottom of the `AppBar`.
class SearchFilterBar extends StatelessWidget implements PreferredSizeWidget {
  const SearchFilterBar({
    required this.search,
    required this.filters,
    super.key,
  });

  final Widget search;
  final List<PillChoice> filters;

  @override
  Size get preferredSize => const Size.fromHeight(124);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        spacing: 12,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: search,
          ),
          ChoicePills(choices: filters),
        ],
      ),
    );
  }
}
