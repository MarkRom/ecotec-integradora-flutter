import 'dart:convert';

import 'package:explorador_territorial/models/ubicacion.dart';
import 'package:explorador_territorial/services/api_territorial.dart';
import 'package:explorador_territorial/services/cache_local.dart';
import 'package:explorador_territorial/widgets/selector_ubicacion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

/// Caché que no guarda nada: así la prueba no toca la base y todo corre
/// dentro del reloj falso de testWidgets.
class _SinCache implements CacheLocal {
  @override
  Future<CopiaCache?> leer(String url) async => null;

  @override
  Future<void> guardar({
    required String url,
    required String cuerpo,
    required DateTime guardado,
    String? etag,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, Object?> _division(
  String id,
  String nombre,
  String tipo,
  int nivel,
  int hijos,
) => {
  'id': id,
  'codigo': id.split('-').last,
  'nombre': nombre,
  'tipo': tipo,
  'nivel': nivel,
  'hijos': hijos,
};

Map<String, Object?> _lista(List<Map<String, Object?>> datos, {int? total}) => {
  'datos': datos,
  'pagina': 1,
  'limite': datos.length,
  'total': total ?? datos.length,
};

const _ruta = [
  {'id': 'EC', 'nombre': 'Ecuador'},
  {'id': 'EC-17', 'nombre': 'Pichincha'},
  {'id': 'EC-1701', 'nombre': 'Distrito Metropolitano de Quito'},
  {'id': 'EC-170150', 'nombre': 'Quito'},
  {'id': 'EC-170112', 'nombre': 'Iñaquito'},
];

http.Response _json(Object cuerpo) => http.Response.bytes(
  utf8.encode(jsonEncode(cuerpo)),
  200,
  headers: {'content-type': 'application/json'},
);

/// Un Ecuador pequeño: Pichincha (en dos páginas) y Guayas, y la rama de Quito.
Future<http.Response> _api(http.Request peticion) async {
  final ruta = peticion.url.path.replaceFirst('/api/territorial/v1', '');
  final pagina = peticion.url.queryParameters['pagina'];
  switch (ruta) {
    case '/paises':
      return _json({
        'datos': [
          {
            'iso2': 'EC',
            'iso3': 'ECU',
            'nombre': 'Ecuador',
            'bandera': '',
            'divisiones': 2,
          },
        ],
        'pagina': 1,
        'limite': 100,
        'total': 1,
      });
    case '/paises/EC/divisiones':
      final pichincha = _division('EC-17', 'Pichincha', 'provincia', 1, 1);
      final guayas = _division('EC-09', 'Guayas', 'provincia', 1, 0);
      return _json({
        'datos': [pagina == '2' ? guayas : pichincha],
        'pagina': pagina == '2' ? 2 : 1,
        'limite': 1,
        'total': 2,
      });
    case '/divisiones/EC-17/hijos':
      return _json(
        _lista([
          _division(
            'EC-1701',
            'Distrito Metropolitano de Quito',
            'canton',
            2,
            1,
          ),
        ]),
      );
    case '/divisiones/EC-1701/hijos':
      return _json(
        _lista([_division('EC-170150', 'Quito', 'parroquia', 3, 1)]),
      );
    case '/divisiones/EC-170150/hijos':
      return _json(
        _lista([_division('EC-170112', 'Iñaquito', 'parroquia_urbana', 4, 0)]),
      );
    case '/divisiones/EC-170112':
      return _json({
        ..._division('EC-170112', 'Iñaquito', 'parroquia_urbana', 4, 0),
        'pais': 'EC',
        'padre_id': 'EC-170150',
        'ruta': _ruta,
      });
  }
  return http.Response('{}', 404);
}

void main() {
  late GlobalKey<FormState> formulario;
  Ubicacion? guardada;

  Future<void> montar(WidgetTester tester, {Ubicacion? inicial}) async {
    formulario = GlobalKey<FormState>();
    guardada = null;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Form(
              key: formulario,
              child: SelectorUbicacion(
                api: ApiTerritorial(
                  cache: _SinCache(),
                  cliente: MockClient(_api),
                ),
                inicial: inicial,
                onSaved: (valor) => guardada = valor,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> elegir(
    WidgetTester tester,
    String etiqueta,
    String texto,
  ) async {
    await tester.ensureVisible(find.text(etiqueta));
    await tester.tap(find.text(etiqueta));
    await tester.pumpAndSettle();
    await tester.tap(find.text(texto).last);
    await tester.pumpAndSettle();
  }

  testWidgets('baja nivel por nivel, trae todas las páginas y arma la ruta', (
    tester,
  ) async {
    await montar(tester);
    expect(find.text('País'), findsOneWidget);
    expect(find.text('Provincia'), findsOneWidget);

    // Sin llegar al último nivel, el campo no valida.
    expect(formulario.currentState!.validate(), isFalse);
    await tester.pump();
    expect(
      find.text('Elige la ubicación hasta el último nivel.'),
      findsOneWidget,
    );

    // Guayas viene en la segunda página.
    await tester.tap(find.text('Provincia'));
    await tester.pumpAndSettle();
    expect(find.text('Guayas'), findsOneWidget);
    await tester.tap(find.text('Pichincha').last);
    await tester.pumpAndSettle();

    await elegir(tester, 'Cantón', 'Distrito Metropolitano de Quito');
    await elegir(tester, 'Parroquia', 'Quito');
    expect(find.text('Parroquia urbana'), findsOneWidget);
    await elegir(tester, 'Parroquia urbana', 'Iñaquito');

    expect(formulario.currentState!.validate(), isTrue);
    formulario.currentState!.save();
    expect(guardada!.divisionId, 'EC-170112');
    expect(guardada!.codigo, '170112');
    expect(
      guardada!.ruta,
      'Iñaquito, Quito, Distrito Metropolitano de Quito, Pichincha',
    );
  });

  testWidgets('al cambiar un nivel se limpian los de abajo', (tester) async {
    await montar(tester);
    await tester.tap(find.text('Provincia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pichincha').last);
    await tester.pumpAndSettle();
    expect(find.text('Cantón'), findsOneWidget);

    // Guayas no tiene hijos: desaparece el desplegable de cantones.
    await tester.tap(find.text('Pichincha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guayas').last);
    await tester.pumpAndSettle();

    expect(find.text('Cantón'), findsNothing);
    expect(formulario.currentState!.validate(), isTrue);
  });

  testWidgets('al editar precarga la cascada con la ruta de la división', (
    tester,
  ) async {
    await montar(
      tester,
      inicial: const Ubicacion(
        divisionId: 'EC-170112',
        codigo: '170112',
        ruta: 'Iñaquito, Quito, Distrito Metropolitano de Quito, Pichincha',
      ),
    );

    // El campo vale desde el principio y la cascada muestra lo guardado.
    expect(formulario.currentState!.validate(), isTrue);
    for (final texto in [
      'Ecuador',
      'Pichincha',
      'Distrito Metropolitano de Quito',
      'Quito',
      'Iñaquito',
    ]) {
      expect(find.text(texto), findsOneWidget, reason: texto);
    }
  });
}
