import 'package:material_ui/material_ui.dart';

import '../models/fuente.dart';
import 'fila_dato.dart';
import 'tarjeta_fuente.dart';

/// La sección "Datos" de Acerca de: versión de los datos y sus fuentes.
/// [salud] es null si no hubo red ni copia; las fuentes salen igual.
class SeccionDatos extends StatelessWidget {
  const SeccionDatos({super.key, required this.salud});

  final Future<Salud?> salud;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Datos', style: Theme.of(context).textTheme.titleMedium),
        FutureBuilder<Salud?>(
          future: salud,
          builder: (context, instantanea) {
            if (instantanea.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(8),
                child: LinearProgressIndicator(),
              );
            }
            final datos = instantanea.data;
            final fuentes = datos?.fuentes ?? Fuente.conocidas;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilaDato(
                  etiqueta: 'Versión',
                  valor: datos?.versionDatos ?? 'No disponible sin conexión',
                ),
                const SizedBox(height: 8),
                for (final fuente in fuentes) TarjetaFuente(fuente: fuente),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        const Text(
          'La API es propia y está en '
          'https://forge.custronix.com/ecotec/api-territorial',
        ),
      ],
    );
  }
}
