import 'package:material_ui/material_ui.dart';

/// Texto para una lista sin elementos, con una acción opcional debajo.
class VistaVacia extends StatelessWidget {
  const VistaVacia({super.key, required this.mensaje, this.accion});

  final String mensaje;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(mensaje, textAlign: TextAlign.center),
            if (accion != null) ...[const SizedBox(height: 16), accion!],
          ],
        ),
      ),
    );
  }
}
