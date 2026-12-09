import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/pais.dart';
import '../services/servicios.dart';
import '../widgets/boton_abrir_pantalla.dart';
import '../widgets/campo_filtro_paises.dart';
import '../widgets/lista_paginada.dart';
import '../widgets/tarjeta_pais.dart';
import 'acerca_screen.dart';
import 'buscar_screen.dart';
import 'favoritos_screen.dart';
import 'rutas.dart';

/// Pantalla de inicio: la lista de países con un filtro por nombre.
class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key, required this.servicios});

  final Servicios servicios;

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  final _controlador = TextEditingController();
  Timer? _espera;

  // Lo que se manda a la API. La API pide mínimo 2 letras, así que con menos
  // muestro todos los países.
  String _filtro = '';

  @override
  void dispose() {
    _espera?.cancel();
    _controlador.dispose();
    super.dispose();
  }

  /// Espero un momento después de la última tecla para no pedir en cada letra.
  void _alEscribir(String texto) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 400), () {
      final limpio = texto.trim();
      final nuevo = limpio.length >= 2 ? limpio : '';
      if (nuevo != _filtro) setState(() => _filtro = nuevo);
    });
  }

  void _limpiar() {
    _controlador.clear();
    _alEscribir('');
  }

  @override
  Widget build(BuildContext context) {
    final servicios = widget.servicios;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorador territorial'),
        actions: [
          BotonAbrirPantalla(
            tooltip: 'Buscar',
            icono: Icons.search,
            destino: (_) => BuscarScreen(servicios: servicios),
          ),
          BotonAbrirPantalla(
            tooltip: 'Favoritos',
            icono: Icons.star_border,
            destino: (_) => FavoritosScreen(servicios: servicios),
          ),
          BotonAbrirPantalla(
            tooltip: 'Acerca de',
            icono: Icons.info_outline,
            destino: (_) => AcercaScreen(servicios: servicios),
          ),
        ],
      ),
      body: Column(
        children: [
          CampoFiltroPaises(
            controlador: _controlador,
            alEscribir: _alEscribir,
            alBorrar: _limpiar,
          ),
          Expanded(
            child: ListaPaginada<Pais>(
              // Otra clave empieza la lista de cero con el filtro nuevo.
              key: ValueKey(_filtro),
              cargar: (pagina) =>
                  servicios.api.paises(q: _filtro, pagina: pagina, limite: 100),
              textoVacio: 'Ningún país coincide con "$_filtro".',
              constructor: (context, pais) => TarjetaPais(
                pais: pais,
                alPulsar: () => abrirPais(
                  context,
                  servicios,
                  iso2: pais.iso2,
                  nombre: pais.nombre,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
