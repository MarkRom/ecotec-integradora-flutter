import 'package:material_ui/material_ui.dart';

import '../models/cliente.dart';
import '../utils/busqueda_clientes.dart';
import 'campo_busqueda_clientes.dart';
import 'filtro_estado_clientes.dart';
import 'lista_clientes_agrupada.dart';
import 'resumen_entregas.dart';
import 'vista_vacia.dart';

/// Lo que muestra la pantalla de clientes cuando ya leyó la base: el resumen,
/// el filtro y la lista agrupada. Sin clientes, invita a agregar el primero.
class PanelClientes extends StatelessWidget {
  const PanelClientes({
    super.key,
    required this.todos,
    required this.porEntregar,
    required this.filtro,
    required this.alCambiarFiltro,
    required this.busqueda,
    required this.alBuscar,
    required this.alAbrir,
    required this.alAgregar,
  });

  final List<Cliente> todos;

  /// Cuántos hay por entregar, venga o no en la lista filtrada.
  final int porEntregar;

  /// Null muestra todos.
  final String? filtro;
  final ValueChanged<String?> alCambiarFiltro;

  /// Texto escrito en el buscador; vacío muestra todos.
  final String busqueda;
  final ValueChanged<String> alBuscar;
  final ValueChanged<Cliente> alAbrir;
  final VoidCallback alAgregar;

  @override
  Widget build(BuildContext context) {
    if (todos.isEmpty) {
      return VistaVacia(
        mensaje:
            'Todavía no tienes clientes. '
            'Agrega el primero para armar tus entregas.',
        accion: FilledButton.icon(
          onPressed: alAgregar,
          icon: const Icon(Icons.person_add),
          label: const Text('Agregar el primer cliente'),
        ),
      );
    }
    // El resumen cuenta sobre todos: no cambia con el filtro.
    final zonas = todos
        .where((c) => !c.estaEntregado)
        .map((c) => c.divisionId)
        .toSet()
        .length;
    final visibles = buscarClientes(
      todos.where((c) => filtro == null || c.estado == filtro).toList(),
      busqueda,
    );
    return Column(
      children: [
        ResumenEntregas(porEntregar: porEntregar, zonas: zonas),
        CampoBusquedaClientes(alCambiar: alBuscar),
        FiltroEstadoClientes(filtro: filtro, alCambiar: alCambiarFiltro),
        Expanded(
          child: visibles.isEmpty
              ? VistaVacia(
                  mensaje: busqueda.trim().isNotEmpty
                      ? 'Ningún cliente coincide con "${busqueda.trim()}".'
                      : filtro == Cliente.entregado
                      ? 'Todavía no hay entregas hechas.'
                      : 'No hay entregas pendientes.',
                )
              : ListaClientesAgrupada(clientes: visibles, alAbrir: alAbrir),
        ),
      ],
    );
  }
}
