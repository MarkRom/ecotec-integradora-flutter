import 'package:material_ui/material_ui.dart';

/// Botón de la AppBar que abre otra pantalla.
class BotonAbrirPantalla extends StatelessWidget {
  const BotonAbrirPantalla({
    super.key,
    required this.tooltip,
    required this.icono,
    required this.destino,
  });

  final String tooltip;
  final IconData icono;
  final WidgetBuilder destino;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icono),
      onPressed: () =>
          Navigator.push(context, MaterialPageRoute<void>(builder: destino)),
    );
  }
}
