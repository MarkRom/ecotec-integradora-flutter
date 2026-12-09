import 'package:material_ui/material_ui.dart';

import '../models/division.dart';

/// La ruta de una división como migas: País › Provincia › Cantón.
class MigasRuta extends StatelessWidget {
  const MigasRuta({super.key, required this.ruta});

  final List<ElementoRuta> ruta;

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.bodyMedium;
    return Semantics(
      label: 'Ruta: ${ruta.map((e) => e.nombre).join(', ')}',
      child: ExcludeSemantics(
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 2,
          children: [
            for (var i = 0; i < ruta.length; i++) ...[
              Text(
                ruta[i].nombre,
                // La última miga es donde estoy: la marco en negrita.
                style: i == ruta.length - 1
                    ? estilo?.copyWith(fontWeight: FontWeight.bold)
                    : estilo,
              ),
              if (i < ruta.length - 1)
                const Icon(Icons.chevron_right, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}
