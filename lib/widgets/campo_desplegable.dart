import 'package:material_ui/material_ui.dart';

/// Un nivel del selector de ubicación: muestra la carga, el error con
/// Reintentar o el desplegable, según el estado de ese nivel.
///
/// [opciones] va de id a texto; es null mientras carga.
class CampoDesplegable extends StatelessWidget {
  const CampoDesplegable({
    super.key,
    required this.etiqueta,
    required this.opciones,
    required this.seleccion,
    required this.alElegir,
    this.error,
    this.alReintentar,
  });

  final String etiqueta;
  final Map<String, String>? opciones;
  final String? seleccion;
  final ValueChanged<String> alElegir;
  final String? error;
  final VoidCallback? alReintentar;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
        ),
        child: Row(
          children: [
            Expanded(child: Text(error!)),
            TextButton.icon(
              onPressed: alReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    final lista = opciones;
    if (lista == null) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
        ),
        child: const LinearProgressIndicator(),
      );
    }
    if (lista.isEmpty) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
        ),
        child: const Text('No hay opciones para elegir.'),
      );
    }
    return DropdownButtonFormField<String>(
      initialValue: lista.containsKey(seleccion) ? seleccion : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: etiqueta,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final e in lista.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (id) {
        if (id != null) alElegir(id);
      },
    );
  }
}
