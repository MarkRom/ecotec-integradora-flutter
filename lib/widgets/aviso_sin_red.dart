import 'package:material_ui/material_ui.dart';

/// Franja que avisa que los datos salen de la caché porque no hay conexión.
class AvisoSinRed extends StatelessWidget {
  const AvisoSinRed({super.key});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: esquema.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.cloud_off, size: 18, color: esquema.onSecondaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Sin conexión. Muestro los datos guardados.',
              style: TextStyle(color: esquema.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
