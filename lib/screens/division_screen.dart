import 'package:material_ui/material_ui.dart';

import '../models/division.dart';
import '../services/api_territorial.dart';
import '../services/servicios.dart';
import '../widgets/detalle_division.dart';
import '../widgets/lista_paginada.dart';
import '../widgets/tarjeta_division.dart';
import '../widgets/vista_futuro.dart';
import 'rutas.dart';

/// Detalle de una división y la lista de lo que tiene dentro.
/// Tocar un hijo abre otra pantalla igual, un nivel más abajo.
class DivisionScreen extends StatefulWidget {
  const DivisionScreen({
    super.key,
    required this.servicios,
    required this.id,
    required this.nombre,
  });

  final Servicios servicios;
  final String id;

  /// Lo recibo para el título mientras llega el detalle.
  final String nombre;

  @override
  State<DivisionScreen> createState() => _DivisionScreenState();
}

class _DivisionScreenState extends State<DivisionScreen> {
  late Future<Respuesta<Division>> _detalle = _pedirDetalle();

  Future<Respuesta<Division>> _pedirDetalle() =>
      widget.servicios.api.division(widget.id);

  @override
  Widget build(BuildContext context) {
    final servicios = widget.servicios;
    return Scaffold(
      appBar: AppBar(title: Text(widget.nombre)),
      body: ListaPaginada<Division>(
        cargar: (pagina) => servicios.api.hijos(widget.id, pagina: pagina),
        textoVacio: 'Esta división no tiene otras divisiones dentro.',
        encabezado: VistaFuturo<Division>(
          futuro: _detalle,
          alReintentar: () => setState(() => _detalle = _pedirDetalle()),
          constructor: (context, division) => DetalleDivision(
            division: division,
            favoritos: servicios.favoritos,
          ),
        ),
        constructor: (context, hijo) => TarjetaDivision(
          division: hijo,
          alPulsar: () => abrirDivision(
            context,
            servicios,
            id: hijo.id,
            nombre: hijo.nombre,
          ),
        ),
      ),
    );
  }
}
