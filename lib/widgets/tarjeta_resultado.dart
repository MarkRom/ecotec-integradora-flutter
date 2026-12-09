import 'package:material_ui/material_ui.dart';

import '../models/division.dart';
import '../models/resultado_busqueda.dart';

/// Tarjeta de un resultado de búsqueda: el nombre y su ruta completa.
class TarjetaResultado extends StatelessWidget {
  const TarjetaResultado({
    super.key,
    required this.resultado,
    required this.alPulsar,
  });

  final ResultadoBusqueda resultado;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Icon(resultado.esPais ? Icons.public : Icons.place_outlined),
        title: Text(resultado.nombre),
        subtitle: Text('${nombreDeTipo(resultado.tipo)} · ${resultado.ruta}'),
        onTap: alPulsar,
      ),
    );
  }
}
