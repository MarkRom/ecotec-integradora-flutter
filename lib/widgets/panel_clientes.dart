import 'package:material_ui/material_ui.dart';

import '../models/cliente.dart';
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
    required this.alAbrir,
    required this.alAgregar,
  });

  final List<Cliente> todos;

  /// Cuántos hay por entregar, venga o no en la lista filtrada.
  final int porEntregar;

  /// Null muestra todos.
  final String? filtro;
  final ValueChanged<String?> alCambiarFiltro;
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
    final visibles = todos
        .where((c) => filtro == null || c.estado == filtro)
        .toList();
        final entregados = todos.where((c) => c.estaEntregado).length;
        final totalClientes = todos.length;
        final progreso = entregados / totalClientes;
        final porcentaje = (progreso * 100).round();
        return Column(
          children: [
            ResumenEntregas(porEntregar: porEntregar, zonas: zonas),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Progreso de entregas',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('$porcentaje%'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progreso,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.green,
                    backgroundColor: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 6),
                  Text('$entregados de $totalClientes clientes entregados'),
                ],
              ),
            ),

            FiltroEstadoClientes(filtro: filtro, alCambiar: alCambiarFiltro),
        Expanded(
          child: visibles.isEmpty
              ? VistaVacia(
                  mensaje: filtro == Cliente.entregado
                      ? 'Todavía no hay entregas hechas.'
                      : 'No hay entregas pendientes.',
                )
              : ListaClientesAgrupada(clientes: visibles, alAbrir: alAbrir),
        ),
      ],
    );
  }
}
