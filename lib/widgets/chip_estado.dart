import 'package:material_ui/material_ui.dart';

import '../models/cliente.dart';

/// Etiqueta con el estado de la entrega. Lleva ícono y texto, no solo color.
class ChipEstado extends StatelessWidget {
  const ChipEstado({super.key, required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final entregado = estado == Cliente.entregado;
    return Chip(
      avatar: Icon(
        entregado ? Icons.check_circle : Icons.schedule,
        size: 18,
        color: entregado ? esquema.onPrimaryContainer : null,
      ),
      label: Text(entregado ? 'Entregado' : 'Por entregar'),
      backgroundColor: entregado ? esquema.primaryContainer : null,
      visualDensity: VisualDensity.compact,
    );
  }
}
