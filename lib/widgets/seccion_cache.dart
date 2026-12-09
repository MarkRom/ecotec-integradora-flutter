import 'package:material_ui/material_ui.dart';

import '../services/cache_local.dart';
import '../utils/formato.dart';
import 'fila_dato.dart';

/// La sección "Caché local" de Acerca de: cuánto hay guardado y el botón para vaciarlo.
class SeccionCache extends StatelessWidget {
  const SeccionCache({
    super.key,
    required this.estadisticas,
    required this.alVaciar,
  });

  final Future<EstadisticasCache> estadisticas;
  final VoidCallback alVaciar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Caché local', style: Theme.of(context).textTheme.titleMedium),
        FutureBuilder<EstadisticasCache>(
          future: estadisticas,
          builder: (context, instantanea) {
            final datos = instantanea.data;
            if (datos == null) return const SizedBox(height: 40);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilaDato(
                  etiqueta: 'Respuestas',
                  valor: formatearNumero(datos.filas),
                ),
                FilaDato(
                  etiqueta: 'Tamaño',
                  valor: formatearBytes(datos.bytes),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: alVaciar,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Vaciar caché'),
        ),
      ],
    );
  }
}
