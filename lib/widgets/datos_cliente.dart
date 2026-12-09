import 'package:material_ui/material_ui.dart';

import '../models/cliente.dart';
import 'chip_estado.dart';
import 'fila_dato.dart';

/// La ficha de un cliente: nombre, estado, contacto y ubicación con su código.
class DatosCliente extends StatelessWidget {
  const DatosCliente({super.key, required this.cliente});

  final Cliente cliente;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                cliente.nombre,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            ChipEstado(estado: cliente.estado),
          ],
        ),
        const SizedBox(height: 12),
        FilaDato(etiqueta: 'Teléfono', valor: cliente.telefono),
        FilaDato(etiqueta: 'Calle', valor: cliente.calle),
        if (cliente.referencia != null)
          FilaDato(etiqueta: 'Referencia', valor: cliente.referencia!),
        FilaDato(etiqueta: 'Ubicación', valor: cliente.ruta),
        if (cliente.codigo != null)
          FilaDato(etiqueta: 'Código', valor: cliente.codigo!),
      ],
    );
  }
}
