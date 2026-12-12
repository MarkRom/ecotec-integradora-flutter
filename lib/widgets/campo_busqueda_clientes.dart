import 'package:material_ui/material_ui.dart';

/// Campo para buscar clientes por nombre o teléfono, con un botón para borrarlo.
class CampoBusquedaClientes extends StatefulWidget {
  const CampoBusquedaClientes({super.key, required this.alCambiar});

  final ValueChanged<String> alCambiar;

  @override
  State<CampoBusquedaClientes> createState() => _CampoBusquedaClientesState();
}

class _CampoBusquedaClientesState extends State<CampoBusquedaClientes> {
  final _controlador = TextEditingController();

  void _cambiar(String texto) {
    setState(() {});
    widget.alCambiar(texto);
  }

  void _borrar() {
    _controlador.clear();
    _cambiar('');
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        controller: _controlador,
        onChanged: _cambiar,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Buscar por nombre o teléfono',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _controlador.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Borrar búsqueda',
                  icon: const Icon(Icons.clear),
                  onPressed: _borrar,
                ),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
