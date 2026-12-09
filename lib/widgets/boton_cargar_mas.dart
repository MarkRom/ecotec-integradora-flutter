import 'package:material_ui/material_ui.dart';

/// Botón al final de una lista paginada.
class BotonCargarMas extends StatelessWidget {
  const BotonCargarMas({
    super.key,
    required this.alPulsar,
    this.cargando = false,
  });

  final VoidCallback alPulsar;
  final bool cargando;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: cargando
            ? const CircularProgressIndicator()
            : OutlinedButton.icon(
                onPressed: alPulsar,
                icon: const Icon(Icons.expand_more),
                label: const Text('Cargar más'),
              ),
      ),
    );
  }
}
