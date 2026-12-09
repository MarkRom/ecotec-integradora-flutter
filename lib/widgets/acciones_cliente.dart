import 'package:material_ui/material_ui.dart';

/// Los botones del detalle de un cliente. No hacen nada por su cuenta:
/// la pantalla decide qué pasa en cada uno.
class AccionesCliente extends StatelessWidget {
  const AccionesCliente({
    super.key,
    required this.entregado,
    required this.alCambiarEstado,
    required this.alCompartir,
    required this.alCopiar,
    required this.alEditar,
    required this.alEliminar,
  });

  final bool entregado;
  final VoidCallback alCambiarEstado;
  final VoidCallback alCompartir;
  final VoidCallback alCopiar;
  final VoidCallback alEditar;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: alCambiarEstado,
          icon: Icon(entregado ? Icons.undo : Icons.check),
          label: Text(entregado ? 'Marcar por entregar' : 'Marcar entregado'),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: alCompartir,
          icon: const Icon(Icons.share),
          label: const Text('Compartir dirección'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: alCopiar,
          icon: const Icon(Icons.copy),
          label: const Text('Copiar'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: alEditar,
                icon: const Icon(Icons.edit),
                label: const Text('Editar'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: alEliminar,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Eliminar'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
