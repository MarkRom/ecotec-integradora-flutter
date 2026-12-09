import 'package:material_ui/material_ui.dart';

import '../services/servicios.dart';
import 'clientes_screen.dart';
import 'inicio_screen.dart';

/// Pantalla de arranque: dos pestañas, los clientes y el explorador territorial.
class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key, required this.servicios});

  final Servicios servicios;

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  int _pestana = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack deja vivas las dos pestañas: no pierden la lista ni el filtro al cambiar.
      body: IndexedStack(
        index: _pestana,
        children: [
          ClientesScreen(servicios: widget.servicios),
          InicioScreen(servicios: widget.servicios),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (i) => setState(() => _pestana = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            selectedIcon: Icon(Icons.local_shipping),
            label: 'Clientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
        ],
      ),
    );
  }
}
