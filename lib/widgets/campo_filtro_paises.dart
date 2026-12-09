import 'package:material_ui/material_ui.dart';

/// Campo de texto que filtra la lista de países, con un botón para borrarlo.
class CampoFiltroPaises extends StatelessWidget {
  const CampoFiltroPaises({
    super.key,
    required this.controlador,
    required this.alEscribir,
    required this.alBorrar,
  });

  final TextEditingController controlador;
  final ValueChanged<String> alEscribir;
  final VoidCallback alBorrar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        controller: controlador,
        onChanged: alEscribir,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Filtrar países por nombre',
          prefixIcon: const Icon(Icons.filter_list),
          suffixIcon: IconButton(
            tooltip: 'Borrar filtro',
            icon: const Icon(Icons.clear),
            onPressed: alBorrar,
          ),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
