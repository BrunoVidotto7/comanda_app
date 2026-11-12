import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';

/// Estrutura das três abas principais, com a barra ao alcance do polegar.
class MainShell extends StatelessWidget {
  const MainShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dialpad), label: 'Mesa'),
            NavigationDestination(
              icon: Icon(Icons.grid_view),
              label: 'Mesas abertas',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              label: 'Cardápio',
            ),
          ],
        ),
      ),
    );
  }
}
