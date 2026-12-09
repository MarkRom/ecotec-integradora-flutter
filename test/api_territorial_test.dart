import 'dart:convert';
import 'dart:io';

import 'package:explorador_territorial/services/api_territorial.dart';
import 'package:explorador_territorial/services/base_datos.dart';
import 'package:explorador_territorial/services/cache_local.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _paisJson = {
  'iso2': 'EC',
  'iso3': 'ECU',
  'nombre': 'Ecuador',
  'capital': 'Quito',
  'region': 'América',
  'subregion': 'América del Sur',
  'poblacion': 18103660,
  'bandera': '🇪🇨',
  'divisiones': 24,
};

// Respuesta con tildes: la caché debe guardarla bien en UTF-8.
http.Response _ok(Object cuerpo, {String etag = 'W/"v1"'}) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(cuerpo)),
      200,
      headers: {'etag': etag},
    );

void main() {
  sqfliteFfiInit();

  late Database db;
  late CacheLocal cache;
  late DateTime reloj;

  setUp(() async {
    db = await BaseDatos.abrir(
      fabrica: databaseFactoryFfi,
      ruta: inMemoryDatabasePath,
    );
    cache = CacheLocal(db);
    reloj = DateTime(2026, 12, 8, 10);
  });

  tearDown(() => db.close());

  ApiTerritorial api(MockClient cliente) =>
      ApiTerritorial(cache: cache, cliente: cliente, ahora: () => reloj);

  test('un 200 devuelve el país y lo guarda en la caché con su ETag', () async {
    final servicio = api(MockClient((_) async => _ok(_paisJson)));

    final respuesta = await servicio.pais('EC');

    expect(respuesta.dato.nombre, 'Ecuador');
    expect(respuesta.sinRed, isFalse);
    final copia = await cache.leer('${_base()}/paises/EC');
    expect(copia, isNotNull);
    expect(copia!.etag, 'W/"v1"');
    expect(copia.cuerpo, contains('América'));
  });

  test('una copia de menos de 24 horas se usa sin pedir a la red', () async {
    var peticiones = 0;
    final servicio = api(
      MockClient((_) async {
        peticiones++;
        return _ok(_paisJson);
      }),
    );

    await servicio.pais('EC');
    reloj = reloj.add(const Duration(hours: 23));
    await servicio.pais('EC');

    expect(peticiones, 1);
  });

  test(
    'una copia vieja se pide con If-None-Match y un 304 la renueva',
    () async {
      final pedidos = <http.Request>[];
      final servicio = api(
        MockClient((peticion) async {
          pedidos.add(peticion);
          return pedidos.length == 1 ? _ok(_paisJson) : http.Response('', 304);
        }),
      );

      await servicio.pais('EC');
      reloj = reloj.add(const Duration(hours: 25));
      final respuesta = await servicio.pais('EC');

      expect(pedidos[1].headers['If-None-Match'], 'W/"v1"');
      expect(respuesta.dato.nombre, 'Ecuador');
      final copia = await cache.leer('${_base()}/paises/EC');
      expect(copia!.guardado, reloj);
    },
  );

  test('sin red y con copia usa la copia y avisa con sinRed', () async {
    var hayRed = true;
    final servicio = api(
      MockClient((_) async {
        if (!hayRed) throw const SocketException('sin red');
        return _ok(_paisJson);
      }),
    );

    await servicio.pais('EC');
    reloj = reloj.add(const Duration(days: 3));
    hayRed = false;
    final respuesta = await servicio.pais('EC');

    expect(respuesta.dato.nombre, 'Ecuador');
    expect(respuesta.sinRed, isTrue);
  });

  test('sin red y sin copia lanza una ApiException en español', () async {
    final servicio = api(
      MockClient((_) async {
        throw http.ClientException('sin red');
      }),
    );

    expect(
      servicio.pais('EC'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensaje,
          'mensaje',
          contains('conexión'),
        ),
      ),
    );
  });

  test(
    'un error JSON de la API se vuelve ApiException con su mensaje',
    () async {
      final servicio = api(
        MockClient(
          (_) async => http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'error': {
                  'codigo': 'no_encontrado',
                  'mensaje': 'No existe el país ZZ.',
                },
              }),
            ),
            404,
          ),
        ),
      );

      expect(
        servicio.pais('ZZ'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.mensaje, 'mensaje', 'No existe el país ZZ.')
              .having((e) => e.codigo, 'codigo', 'no_encontrado')
              .having((e) => e.estado, 'estado', 404),
        ),
      );
      // Un error no se guarda en la caché.
      expect((await cache.estadisticas()).filas, 0);
    },
  );

  test('los parámetros vacíos no viajan en la URL', () async {
    late Uri pedida;
    final servicio = api(
      MockClient((peticion) async {
        pedida = peticion.url;
        return _ok({'datos': [], 'pagina': 1, 'limite': 50, 'total': 0});
      }),
    );

    await servicio.paises(q: '', region: null, pagina: 2);

    expect(pedida.queryParameters, {'pagina': '2', 'limite': '50'});
  });
}

String _base() => 'https://prog-movil.custronix.com/api/territorial/v1';
