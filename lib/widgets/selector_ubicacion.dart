import 'package:material_ui/material_ui.dart';

import '../models/division.dart';
import '../models/pais.dart';
import '../models/ubicacion.dart';
import '../services/api_territorial.dart';
import '../utils/errores.dart';
import '../utils/paginas.dart';
import 'campo_desplegable.dart';

/// Un nivel de la cascada: sus opciones, la que se eligió y si falló.
class _Nivel {
  _Nivel(this.cargar);

  /// Pide todas las divisiones de este nivel. Se vuelve a llamar al reintentar.
  final Future<List<Division>> Function() cargar;
  List<Division>? opciones;
  String? error;
  String? seleccion;

  Division? get elegida {
    for (final d in opciones ?? const <Division>[]) {
      if (d.id == seleccion) return d;
    }
    return null;
  }

  /// "Provincia", "Cantón"... según el tipo de sus elementos.
  /// Mientras carga no sé el tipo: uso una etiqueta general.
  String get etiqueta {
    final lista = opciones;
    if (lista == null || lista.isEmpty) return 'División';
    final tipo = lista.first.tipo;
    return lista.every((d) => d.tipo == tipo) ? nombreDeTipo(tipo) : 'División';
  }
}

/// Campo de formulario para elegir una ubicación en cascada:
/// País › nivel 1 › nivel 2 › ... hasta una división sin hijos.
///
/// El valor es null mientras falte algún nivel, y por eso el validador falla
/// también si un nivel todavía carga o dio error. Con [inicial] (al editar)
/// el campo vale eso desde el principio y reconstruye la cascada en segundo plano.
class SelectorUbicacion extends FormField<Ubicacion> {
  SelectorUbicacion({
    super.key,
    required ApiTerritorial api,
    Ubicacion? inicial,
    super.onSaved,
    String paisPorOmision = 'EC',
  }) : super(
         initialValue: inicial,
         validator: (valor) =>
             valor == null ? 'Elige la ubicación hasta el último nivel.' : null,
         builder: (campo) => Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             _Cascada(
               api: api,
               inicial: inicial,
               paisPorOmision: paisPorOmision,
               alCambiar: campo.didChange,
             ),
             if (campo.errorText != null)
               Padding(
                 padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                 child: Text(
                   campo.errorText!,
                   style: TextStyle(
                     color: Theme.of(campo.context).colorScheme.error,
                   ),
                 ),
               ),
           ],
         ),
       );
}

class _Cascada extends StatefulWidget {
  const _Cascada({
    required this.api,
    required this.inicial,
    required this.paisPorOmision,
    required this.alCambiar,
  });

  final ApiTerritorial api;
  final Ubicacion? inicial;
  final String paisPorOmision;
  final ValueChanged<Ubicacion?> alCambiar;

  @override
  State<_Cascada> createState() => _CascadaState();
}

class _CascadaState extends State<_Cascada> {
  final _niveles = <_Nivel>[];
  List<Pais>? _paises;
  String? _errorPaises;
  late String _pais = widget.paisPorOmision;

  // Al editar, la cascada se reconstruye con `division(id)`.
  late bool _precargando = widget.inicial != null;
  String? _errorPrecarga;

  ApiTerritorial get _api => widget.api;

  @override
  void initState() {
    super.initState();
    _cargarPaises();
    if (widget.inicial != null) {
      _precargar();
    } else {
      _abrirNivelDelPais();
    }
  }

  _Nivel _nivelDelPais(String iso2) => _Nivel(
    () => cargarTodasLasPaginas(
      (p) => _api.divisionesDelPais(iso2, pagina: p, limite: 100),
    ),
  );

  _Nivel _nivelDeHijos(String id) => _Nivel(
    () => cargarTodasLasPaginas((p) => _api.hijos(id, pagina: p, limite: 100)),
  );

  // Una respuesta que llega tarde no debe pintar si ya cambiaron el nivel.
  bool _vigente(_Nivel nivel) => mounted && _niveles.contains(nivel);

  void _abrirNivelDelPais() {
    final nivel = _nivelDelPais(_pais);
    _niveles.add(nivel);
    _cargar(nivel);
  }

  Future<void> _cargar(_Nivel nivel) async {
    try {
      final opciones = await nivel.cargar();
      if (_vigente(nivel)) setState(() => nivel.opciones = opciones);
    } catch (e) {
      if (_vigente(nivel)) setState(() => nivel.error = mensajeDeError(e));
    }
  }

  void _reintentar(_Nivel nivel) {
    setState(() => nivel.error = null);
    _cargar(nivel);
  }

  Future<void> _cargarPaises() async {
    try {
      final paises = await cargarTodasLasPaginas(
        (p) => _api.paises(pagina: p, limite: 100),
      );
      if (mounted) setState(() => _paises = paises);
    } catch (e) {
      if (mounted) setState(() => _errorPaises = mensajeDeError(e));
    }
  }

  void _reintentarPaises() {
    setState(() => _errorPaises = null);
    _cargarPaises();
  }

  Future<void> _precargar() async {
    try {
      final division = (await _api.division(widget.inicial!.divisionId)).dato;
      final ruta = division.ruta;
      if (ruta.length < 2) throw const FormatException('Ruta sin país.');
      final niveles = [
        for (var i = 1; i < ruta.length; i++)
          (i == 1
                ? _nivelDelPais(ruta.first.id)
                : _nivelDeHijos(ruta[i - 1].id))
            ..seleccion = ruta[i].id,
      ];
      final listas = await Future.wait(niveles.map((n) => n.cargar()));
      if (!mounted) return;
      setState(() {
        for (var i = 0; i < niveles.length; i++) {
          niveles[i].opciones = listas[i];
        }
        _pais = ruta.first.id;
        _niveles
          ..clear()
          ..addAll(niveles);
        _precargando = false;
        _errorPrecarga = null;
      });
      // Si la API ya le puso hijos a la división guardada, falta un nivel.
      if (division.hijos > 0) _abrirNivelDeHijos(division.id);
    } catch (e) {
      if (mounted) {
        setState(() {
          _precargando = false;
          _errorPrecarga = mensajeDeError(e);
        });
      }
    }
  }

  void _reintentarPrecarga() {
    setState(() {
      _precargando = true;
      _errorPrecarga = null;
    });
    _precargar();
  }

  void _abrirNivelDeHijos(String id) {
    final nivel = _nivelDeHijos(id);
    setState(() => _niveles.add(nivel));
    _cargar(nivel);
    widget.alCambiar(null);
  }

  void _elegirPais(String iso2) {
    if (iso2 == _pais) return;
    setState(() {
      _pais = iso2;
      _niveles.clear();
    });
    _abrirNivelDelPais();
    widget.alCambiar(null);
  }

  void _elegir(int indice, String id) {
    final nivel = _niveles[indice];
    if (id == nivel.seleccion) return;
    setState(() {
      // Al cambiar un nivel se limpian los de abajo.
      _niveles.removeRange(indice + 1, _niveles.length);
      nivel.seleccion = id;
    });
    if (nivel.elegida!.hijos > 0) {
      _abrirNivelDeHijos(id);
    } else {
      widget.alCambiar(_ubicacion());
    }
  }

  /// La ruta sale de lo elegido en cada nivel: va del más chico al más grande.
  Ubicacion _ubicacion() {
    final elegidas = _niveles.map((n) => n.elegida!).toList();
    return Ubicacion(
      divisionId: elegidas.last.id,
      codigo: elegidas.last.codigo,
      ruta: elegidas.reversed.map((d) => d.nombre).join(', '),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_precargando) {
      return const InputDecorator(
        decoration: InputDecoration(
          labelText: 'Ubicación',
          border: OutlineInputBorder(),
        ),
        child: LinearProgressIndicator(),
      );
    }
    if (_errorPrecarga != null) {
      return CampoDesplegable(
        etiqueta: 'Ubicación guardada',
        opciones: null,
        seleccion: null,
        alElegir: (_) {},
        error: '${widget.inicial!.ruta}\n$_errorPrecarga',
        alReintentar: _reintentarPrecarga,
      );
    }
    return Column(
      children: [
        CampoDesplegable(
          etiqueta: 'País',
          opciones: _paises == null
              ? null
              : {for (final p in _paises!) p.iso2: p.nombre},
          seleccion: _pais,
          alElegir: _elegirPais,
          error: _errorPaises,
          alReintentar: _reintentarPaises,
        ),
        for (var i = 0; i < _niveles.length; i++) ...[
          const SizedBox(height: 16),
          CampoDesplegable(
            key: ObjectKey(_niveles[i]),
            etiqueta: _niveles[i].etiqueta,
            opciones: _niveles[i].opciones == null
                ? null
                : {for (final d in _niveles[i].opciones!) d.id: d.nombre},
            seleccion: _niveles[i].seleccion,
            alElegir: (id) => _elegir(i, id),
            error: _niveles[i].error,
            alReintentar: () => _reintentar(_niveles[i]),
          ),
        ],
      ],
    );
  }
}
