import 'package:material_ui/material_ui.dart';

import '../models/division.dart';

/// Tarjeta de una división en las listas de país y de división.
class TarjetaDivision extends StatelessWidget {
  const TarjetaDivision({
    super.key,
    required this.division,
    required this.alPulsar,
  });

  final Division division;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final subtitulo = [
      division.tipoLegible,
      if (division.hijos > 0) '${division.hijos} dentro',
      if (division.cabecera == true) 'cabecera cantonal',
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        title: Text(division.nombre),
        subtitle: Text(subtitulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: alPulsar,
      ),
    );
  }
}
