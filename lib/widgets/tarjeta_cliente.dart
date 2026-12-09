import 'package:material_ui/material_ui.dart';

import '../models/cliente.dart';
import 'chip_estado.dart';

/// Tarjeta de un cliente en la lista de entregas.
class TarjetaCliente extends StatelessWidget {
  const TarjetaCliente({
    super.key,
    required this.cliente,
    required this.alPulsar,
  });

  final Cliente cliente;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        title: Text(cliente.nombre),
        subtitle: Text(
          cliente.calle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: ChipEstado(estado: cliente.estado),
        onTap: alPulsar,
      ),
    );
  }
}
