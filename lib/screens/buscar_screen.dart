import 'package:material_ui/material_ui.dart';

import '../models/pagina.dart';
import '../models/resultado_busqueda.dart';
import '../services/api_territorial.dart';
import '../services/servicios.dart';
import '../widgets/formulario_busqueda.dart';
import '../widgets/lista_resultados.dart';
import '../widgets/vista_futuro.dart';
import '../widgets/vista_vacia.dart';
import 'rutas.dart';

/// Búsqueda en países y divisiones, con un filtro opcional por país (R7).
class BuscarScreen extends StatefulWidget {
  const BuscarScreen({super.key, required this.servicios});

  final Servicios servicios;

  @override
  State<BuscarScreen> createState() => _BuscarScreenState();
}

class _BuscarScreenState extends State<BuscarScreen> {
  final _formulario = GlobalKey<FormState>();
  final _texto = TextEditingController();
  final _pais = TextEditingController();
  Future<Respuesta<Pagina<ResultadoBusqueda>>>? _resultados;

  @override
  void dispose() {
    _texto.dispose();
    _pais.dispose();
    super.dispose();
  }

  void _buscar() {
    // Si el formulario no valida, no hay petición: los errores salen bajo cada campo.
    if (!_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final pais = _pais.text.trim();
    setState(() {
      _resultados = widget.servicios.api.buscar(
        _texto.text.trim(),
        pais: pais.isEmpty ? null : pais.toUpperCase(),
      );
    });
  }

  void _abrir(ResultadoBusqueda resultado) {
    if (resultado.esPais) {
      abrirPais(
        context,
        widget.servicios,
        iso2: resultado.id,
        nombre: resultado.nombre,
      );
    } else {
      abrirDivision(
        context,
        widget.servicios,
        id: resultado.id,
        nombre: resultado.nombre,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final futuro = _resultados;
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar')),
      body: ListView(
        children: [
          FormularioBusqueda(
            formulario: _formulario,
            texto: _texto,
            pais: _pais,
            alBuscar: _buscar,
          ),
          if (futuro == null)
            const VistaVacia(
              mensaje:
                  'Escribe un nombre y pulsa Buscar. '
                  'Busco en países, provincias, cantones, estados y ciudades.',
            )
          else
            VistaFuturo<Pagina<ResultadoBusqueda>>(
              futuro: futuro,
              alReintentar: _buscar,
              constructor: (context, pagina) => ListaResultados(
                pagina: pagina,
                texto: _texto.text.trim(),
                alAbrir: _abrir,
              ),
            ),
        ],
      ),
    );
  }
}
