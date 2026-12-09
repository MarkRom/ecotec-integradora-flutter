import 'package:material_ui/material_ui.dart';

import '../models/cliente.dart';
import 'encabezado_zona.dart';
import 'tarjeta_cliente.dart';

/// Los clientes agrupados por zona: un encabezado y debajo sus tarjetas.
/// Agrupo por división y no por nombre, porque dos parroquias pueden llamarse igual.
/// Espera la lista ya ordenada por ruta, como la entrega el repositorio.
class ListaClientesAgrupada extends StatelessWidget {
  const ListaClientesAgrupada({
    super.key,
    required this.clientes,
    required this.alAbrir,
  });

  final List<Cliente> clientes;
  final ValueChanged<Cliente> alAbrir;

  /// Encabezados y tarjetas en una sola lista para el ListView.builder.
  List<Object> _filas() {
    final grupos = <String, List<Cliente>>{};
    for (final c in clientes) {
      (grupos[c.divisionId] ??= []).add(c);
    }
    return [
      for (final grupo in grupos.values) ...[
        (zona: grupo.first.zona, total: grupo.length),
        ...grupo,
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final filas = _filas();
    return ListView.builder(
      // Espacio para que el botón flotante no tape la última tarjeta.
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: filas.length,
      itemBuilder: (context, i) {
        final fila = filas[i];
        if (fila is Cliente) {
          return TarjetaCliente(cliente: fila, alPulsar: () => alAbrir(fila));
        }
        final grupo = fila as ({String zona, int total});
        return EncabezadoZona(zona: grupo.zona, total: grupo.total);
      },
    );
  }
}
