import 'package:material_ui/material_ui.dart';

/// Texto para una lista sin elementos.
class VistaVacia extends StatelessWidget {
  const VistaVacia({super.key, required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(child: Text(mensaje, textAlign: TextAlign.center)),
    );
  }
}
