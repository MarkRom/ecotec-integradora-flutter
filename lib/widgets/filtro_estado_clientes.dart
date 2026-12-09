import 'package:material_ui/material_ui.dart';

import '../models/cliente.dart';

/// Filtro de la lista de clientes: por entregar, entregados o todos.
/// El valor null es "todos".
class FiltroEstadoClientes extends StatelessWidget {
  const FiltroEstadoClientes({
    super.key,
    required this.filtro,
    required this.alCambiar,
  });

  final String? filtro;
  final ValueChanged<String?> alCambiar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SegmentedButton<String?>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: Cliente.porEntregar,
            label: Text('Por entregar'),
          ),
          ButtonSegment(value: Cliente.entregado, label: Text('Entregados')),
          ButtonSegment(value: null, label: Text('Todos')),
        ],
        selected: {filtro},
        onSelectionChanged: (seleccion) => alCambiar(seleccion.first),
      ),
    );
  }
}
