import 'package:material_ui/material_ui.dart';

/// "Por entregar: 5 en 3 zonas". No depende del filtro de la lista.
class ResumenEntregas extends StatelessWidget {
  const ResumenEntregas({
    super.key,
    required this.porEntregar,
    required this.zonas,
  });

  final int porEntregar;
  final int zonas;

  @override
  Widget build(BuildContext context) {
    final texto = porEntregar == 0
        ? 'Por entregar: ninguno'
        : 'Por entregar: $porEntregar en $zonas ${zonas == 1 ? 'zona' : 'zonas'}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
