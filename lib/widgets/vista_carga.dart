import 'package:material_ui/material_ui.dart';

/// Indicador de carga centrado. Sirve a pantalla completa y dentro de una lista.
class VistaCarga extends StatelessWidget {
  const VistaCarga({super.key, this.mensaje});

  final String? mensaje;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (mensaje != null) ...[
              const SizedBox(height: 16),
              Text(mensaje!),
            ],
          ],
        ),
      ),
    );
  }
}
