import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/division.dart';
import '../models/fuente.dart';
import '../models/pagina.dart';
import '../models/pais.dart';
import '../models/resultado_busqueda.dart';
import 'api_config.dart';
import 'cache_local.dart';

/// Error de la API o de la conexión, con un mensaje listo para mostrar.
class ApiException implements Exception {
  const ApiException(this.mensaje, {this.codigo, this.estado});

  final String mensaje;

  /// Código de la API (`no_encontrado`, `parametro_invalido`...), si lo hubo.
  final String? codigo;

  /// Código HTTP, si el servidor llegó a contestar.
  final int? estado;

  @override
  String toString() => mensaje;
}

/// Un dato más el aviso de si salió de la caché por falta de red.
class Respuesta<T> {
  const Respuesta(this.dato, {this.sinRed = false});

  final T dato;

  /// `true` si no pude llegar al servidor y usé la copia guardada,
  /// aunque tenga más de 24 horas.
  final bool sinRed;
}

/// Cliente de la API territorial con caché en sqflite.
///
/// Regla de cada consulta:
/// 1. Copia de menos de 24 horas: la uso sin red.
/// 2. Copia más vieja: pido con `If-None-Match`. Un 304 renueva la fecha.
///    Un 200 reemplaza cuerpo y ETag.
/// 3. Sin red y con copia: uso la copia y lo aviso con `sinRed`.
/// 4. Sin red y sin copia: lanzo una `ApiException`.
class ApiTerritorial {
  ApiTerritorial({
    required this._cache,
    http.Client? cliente,
    DateTime Function()? ahora,
  }) : _cliente = cliente ?? http.Client(),
       _ahora = ahora ?? DateTime.now;

  final CacheLocal _cache;
  final http.Client _cliente;
  final DateTime Function() _ahora;

  Future<Respuesta<Salud>> salud() => _consultar('/salud', {}, Salud.fromJson);

  Future<Respuesta<Pagina<Pais>>> paises({
    String? q,
    String? region,
    int pagina = 1,
    int limite = 50,
  }) => _consultar('/paises', {
    'q': q,
    'region': region,
    'pagina': pagina,
    'limite': limite,
  }, (json) => Pagina.fromJson(json, Pais.fromJson));

  Future<Respuesta<Pais>> pais(String iso2) =>
      _consultar('/paises/${Uri.encodeComponent(iso2)}', {}, Pais.fromJson);

  Future<Respuesta<Pagina<Division>>> divisionesDelPais(
    String iso2, {
    String? q,
    int pagina = 1,
    int limite = 50,
  }) => _consultar('/paises/${Uri.encodeComponent(iso2)}/divisiones', {
    'q': q,
    'pagina': pagina,
    'limite': limite,
  }, (json) => Pagina.fromJson(json, Division.fromJson));

  Future<Respuesta<Division>> division(String id) => _consultar(
    '/divisiones/${Uri.encodeComponent(id)}',
    {},
    Division.fromJson,
  );

  Future<Respuesta<Pagina<Division>>> hijos(
    String id, {
    String? q,
    int pagina = 1,
    int limite = 50,
  }) => _consultar('/divisiones/${Uri.encodeComponent(id)}/hijos', {
    'q': q,
    'pagina': pagina,
    'limite': limite,
  }, (json) => Pagina.fromJson(json, Division.fromJson));

  /// `/buscar` siempre contesta la página 1, por eso no recibe `pagina`.
  Future<Respuesta<Pagina<ResultadoBusqueda>>> buscar(
    String q, {
    String? pais,
    int limite = 20,
  }) => _consultar('/buscar', {
    'q': q,
    'pais': pais,
    'limite': limite,
  }, (json) => Pagina.fromJson(json, ResultadoBusqueda.fromJson));

  Future<Respuesta<T>> _consultar<T>(
    String ruta,
    Map<String, Object?> parametros,
    T Function(Map<String, dynamic>) desdeJson,
  ) async {
    final url = _armarUrl(ruta, parametros);
    final copia = await _cache.leer(url.toString());
    final ahora = _ahora();

    if (copia != null &&
        ahora.difference(copia.guardado) < ApiConfig.vigenciaCache) {
      return Respuesta(_leerCuerpo(copia.cuerpo, desdeJson));
    }

    final http.Response respuesta;
    try {
      respuesta = await _cliente
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              if (copia?.etag != null) 'If-None-Match': copia!.etag!,
            },
          )
          .timeout(ApiConfig.esperaMaxima);
    } on TimeoutException {
      return _sinRed(copia, desdeJson);
    } on IOException {
      return _sinRed(copia, desdeJson);
    } on http.ClientException {
      return _sinRed(copia, desdeJson);
    }

    if (respuesta.statusCode == 304 && copia != null) {
      // El servidor confirma que mi copia sigue vigente.
      await _cache.marcarRenovada(copia.url, ahora);
      return Respuesta(_leerCuerpo(copia.cuerpo, desdeJson));
    }

    // La API contesta en UTF-8. Decodifico los bytes yo mismo porque, si falta
    // el charset, http usa latin1 y se rompen las tildes.
    final cuerpo = utf8.decode(respuesta.bodyBytes, allowMalformed: true);

    if (respuesta.statusCode == 200) {
      final dato = _leerCuerpo(cuerpo, desdeJson);
      // Guardo después de leer: no quiero una copia que no se pueda interpretar.
      await _cache.guardar(
        url: url.toString(),
        cuerpo: cuerpo,
        guardado: ahora,
        etag: respuesta.headers['etag'],
      );
      return Respuesta(dato);
    }

    throw _errorDeApi(respuesta.statusCode, cuerpo);
  }

  Uri _armarUrl(String ruta, Map<String, Object?> parametros) {
    final consulta = {
      for (final e in parametros.entries)
        if (e.value != null && e.value.toString().isNotEmpty)
          e.key: e.value.toString(),
    };
    return Uri.parse('${ApiConfig.urlBase}$ruta')
        .replace(queryParameters: consulta.isEmpty ? null : consulta);
  }

  Respuesta<T> _sinRed<T>(
    CopiaCache? copia,
    T Function(Map<String, dynamic>) desdeJson,
  ) {
    if (copia == null) {
      throw const ApiException(
        'No hay conexión y todavía no tengo guardados estos datos. '
        'Revisa tu internet e inténtalo otra vez.',
      );
    }
    return Respuesta(_leerCuerpo(copia.cuerpo, desdeJson), sinRed: true);
  }

  T _leerCuerpo<T>(String cuerpo, T Function(Map<String, dynamic>) desdeJson) {
    try {
      return desdeJson(jsonDecode(cuerpo) as Map<String, dynamic>);
    } on FormatException {
      throw const ApiException('La respuesta del servidor no se pudo leer.');
    } on TypeError {
      throw const ApiException(
        'La respuesta del servidor no tiene el formato esperado.',
      );
    }
  }

  /// Convierte `{"error": {"codigo", "mensaje"}}` en una `ApiException`.
  ApiException _errorDeApi(int estado, String cuerpo) {
    try {
      final error =
          (jsonDecode(cuerpo) as Map<String, dynamic>)['error']
              as Map<String, dynamic>;
      return ApiException(
        error['mensaje'] as String,
        codigo: error['codigo'] as String?,
        estado: estado,
      );
    } catch (_) {
      return ApiException(
        'El servidor respondió con el error $estado.',
        estado: estado,
      );
    }
  }
}
