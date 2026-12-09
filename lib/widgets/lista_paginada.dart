import 'package:material_ui/material_ui.dart';

import '../models/pagina.dart';
import '../services/api_territorial.dart';
import '../utils/errores.dart';
import 'aviso_sin_red.dart';
import 'boton_cargar_mas.dart';
import 'vista_carga.dart';
import 'vista_error.dart';
import 'vista_vacia.dart';

typedef CargarPagina<T> = Future<Respuesta<Pagina<T>>> Function(int pagina);

/// Lista con ListView.builder que pide la página 1 al abrirse y las siguientes
/// con "Cargar más". Maneja la carga, el error con reintento y la lista vacía,
/// así las tres pantallas con listas no repiten esa lógica.
///
/// Si la consulta cambia (otro filtro), hay que darle otra `key` para que
/// empiece de nuevo.
class ListaPaginada<T> extends StatefulWidget {
  const ListaPaginada({
    super.key,
    required this.cargar,
    required this.constructor,
    this.encabezado,
    this.textoVacio = 'No hay resultados.',
  });

  final CargarPagina<T> cargar;
  final Widget Function(BuildContext context, T elemento) constructor;

  /// Va arriba de la lista y se desplaza con ella.
  final Widget? encabezado;
  final String textoVacio;

  @override
  State<ListaPaginada<T>> createState() => _ListaPaginadaState<T>();
}

class _ListaPaginadaState<T> extends State<ListaPaginada<T>> {
  final _elementos = <T>[];
  int _pagina = 0;
  bool _hayMas = false;
  bool _cargando = true;
  bool _cargandoMas = false;
  bool _sinRed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarPrimera();
  }

  Future<void> _cargarPrimera() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final respuesta = await widget.cargar(1);
      if (!mounted) return;
      setState(() {
        _elementos
          ..clear()
          ..addAll(respuesta.dato.datos);
        _pagina = 1;
        _hayMas = respuesta.dato.hayMas;
        _sinRed = respuesta.sinRed;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = mensajeDeError(e);
        _cargando = false;
      });
    }
  }

  Future<void> _cargarMas() async {
    setState(() => _cargandoMas = true);
    try {
      final respuesta = await widget.cargar(_pagina + 1);
      if (!mounted) return;
      setState(() {
        _elementos.addAll(respuesta.dato.datos);
        _pagina++;
        _hayMas = respuesta.dato.hayMas;
        _sinRed = _sinRed || respuesta.sinRed;
        _cargandoMas = false;
      });
    } catch (e) {
      if (!mounted) return;
      // Dejo lo ya cargado en pantalla y aviso; el botón sigue para reintentar.
      setState(() => _cargandoMas = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensajeDeError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final encabezado = widget.encabezado;
    if (_cargando || _error != null || _elementos.isEmpty) {
      return ListView(
        children: [
          ?encabezado,
          if (_cargando)
            const VistaCarga()
          else if (_error != null)
            VistaError(mensaje: _error!, alReintentar: _cargarPrimera)
          else
            VistaVacia(mensaje: widget.textoVacio),
        ],
      );
    }

    final conEncabezado = encabezado == null ? 0 : 1;
    final conAviso = _sinRed ? 1 : 0;
    return ListView.builder(
      itemCount:
          conEncabezado + conAviso + _elementos.length + (_hayMas ? 1 : 0),
      itemBuilder: (context, indice) {
        if (indice < conEncabezado) return _Conservar(child: encabezado!);
        if (indice < conEncabezado + conAviso) return const AvisoSinRed();
        final i = indice - conEncabezado - conAviso;
        if (i == _elementos.length) {
          return BotonCargarMas(alPulsar: _cargarMas, cargando: _cargandoMas);
        }
        return widget.constructor(context, _elementos[i]);
      },
    );
  }
}

/// ListView.builder destruye lo que sale de pantalla. El encabezado tiene su
/// propia consulta (el detalle del país); lo conservo para que no se pida de
/// nuevo ni parpadee al volver a subir.
class _Conservar extends StatefulWidget {
  const _Conservar({required this.child});

  final Widget child;

  @override
  State<_Conservar> createState() => _ConservarState();
}

class _ConservarState extends State<_Conservar>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
