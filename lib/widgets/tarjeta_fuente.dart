import 'package:material_ui/material_ui.dart';

import '../models/fuente.dart';

/// Una fuente de datos con su versión, licencia y enlace.
class TarjetaFuente extends StatelessWidget {
  const TarjetaFuente({super.key, required this.fuente});

  final Fuente fuente;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fuente.nombre, style: tema.titleSmall),
            const SizedBox(height: 4),
            Text('Versión: ${fuente.version}'),
            Text('Licencia: ${fuente.licencia}'),
            // Selecciono el texto para poder copiar el enlace: no hay navegador integrado.
            SelectableText(fuente.url, style: tema.bodySmall),
          ],
        ),
      ),
    );
  }
}
