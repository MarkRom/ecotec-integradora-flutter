import 'package:material_ui/material_ui.dart';

import '../models/division.dart';
import '../models/pais.dart';
import '../services/api_territorial.dart';
import '../services/servicios.dart';
import '../widgets/detalle_pais.dart';
import '../widgets/lista_paginada.dart';
import '../widgets/tarjeta_division.dart';
import '../widgets/vista_futuro.dart';
import 'rutas.dart';

/// Detalle de un país y la lista de sus divisiones de primer nivel.
class PaisScreen extends StatefulWidget {
  const PaisScreen({
    super.key,
    required this.servicios,
    required this.iso2,
    required this.nombre,
  });

  final Servicios servicios;
  final String iso2;

  /// Lo recibo para el título mientras llega el detalle.
  final String nombre;

  @override
  State<PaisScreen> createState() => _PaisScreenState();
}

class _PaisScreenState extends State<PaisScreen> {
  late Future<Respuesta<Pais>> _detalle = _pedirDetalle();

  Future<Respuesta<Pais>> _pedirDetalle() =>
      widget.servicios.api.pais(widget.iso2);

  @override
  Widget build(BuildContext context) {
    final servicios = widget.servicios;
    return Scaffold(
      appBar: AppBar(title: Text(widget.nombre)),
      body: ListaPaginada<Division>(
        cargar: (pagina) =>
            servicios.api.divisionesDelPais(widget.iso2, pagina: pagina),
        textoVacio: 'Este país no tiene divisiones cargadas.',
        encabezado: VistaFuturo<Pais>(
          futuro: _detalle,
          alReintentar: () => setState(() => _detalle = _pedirDetalle()),
          constructor: (context, pais) =>
              DetallePais(pais: pais, favoritos: servicios.favoritos),
        ),
        constructor: (context, division) => TarjetaDivision(
          division: division,
          alPulsar: () => abrirDivision(
            context,
            servicios,
            id: division.id,
            nombre: division.nombre,
          ),
        ),
      ),
    );
  }
}
