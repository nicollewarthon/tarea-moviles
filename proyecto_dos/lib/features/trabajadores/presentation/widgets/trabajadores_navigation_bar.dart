import 'package:flutter/material.dart';

/// Navegación principal entre el formulario y el listado de trabajadores.
class TrabajadoresNavigationBar extends StatelessWidget {
  const TrabajadoresNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.person_add_outlined),
          selectedIcon: Icon(Icons.person_add),
          label: 'Registro',
        ),
        NavigationDestination(
          icon: Icon(Icons.list_alt_outlined),
          selectedIcon: Icon(Icons.list_alt),
          label: 'Trabajadores',
        ),
      ],
    );
  }
}
