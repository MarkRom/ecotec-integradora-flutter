import 'package:material_ui/material_ui.dart';

import '../models/pais.dart';

/// Tarjeta de un país en la lista de inicio.
class TarjetaPais extends StatelessWidget {
  const TarjetaPais({super.key, required this.pais, required this.alPulsar});

  final Pais pais;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final detalle = [
      if (pais.capital != null) pais.capital!,
      if (pais.region != null) pais.region!,
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Text(pais.bandera, style: const TextStyle(fontSize: 32)),
        title: Text(pais.nombre),
        subtitle: detalle.isEmpty ? null : Text(detalle),
        trailing: const Icon(Icons.chevron_right),
        onTap: alPulsar,
      ),
    );
  }
}
