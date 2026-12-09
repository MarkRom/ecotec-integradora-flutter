import 'package:explorador_territorial/models/division.dart';
import 'package:explorador_territorial/models/pagina.dart';
import 'package:explorador_territorial/models/pais.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Pais.fromJson', () {
    test('lee un elemento de la lista y deja nulos los campos del detalle', () {
      final pais = Pais.fromJson({
        'iso2': 'EC',
        'iso3': 'ECU',
        'nombre': 'Ecuador',
        'capital': 'Quito',
        'region': 'América',
        'subregion': 'América del Sur',
        'poblacion': 18103660,
        'bandera': '🇪🇨',
        'divisiones': 24,
      });
      expect(pais.nombre, 'Ecuador');
      expect(pais.poblacion, 18103660);
      expect(pais.divisiones, 24);
      expect(pais.moneda, isNull);
      expect(pais.zonasHorarias, isEmpty);
    });

    test('lee el detalle con moneda y acepta capital y población nulas', () {
      final pais = Pais.fromJson({
        'iso2': 'AQ',
        'iso3': 'ATA',
        'nombre': 'Antártida',
        'capital': null,
        'region': 'Antártida',
        'subregion': null,
        'poblacion': null,
        'bandera': '🇦🇶',
        'divisiones': 0,
        'moneda': {
          'codigo': 'AAD',
          'nombre': 'Antarctican dollar',
          'simbolo': r'$',
        },
        'zonas_horarias': ['Antarctica/Casey'],
        'tipo_division': 'estado',
        'latitud': -74.65,
      });
      expect(pais.capital, isNull);
      expect(pais.poblacion, isNull);
      expect(pais.moneda?.codigo, 'AAD');
      expect(pais.zonasHorarias, ['Antarctica/Casey']);
      expect(pais.latitud, -74.65);
      expect(pais.nivelUnoPlural, 'Estados');
    });
  });

  group('Division.fromJson', () {
    test('lee un hijo de una lista, con la marca de cabecera', () {
      final division = Division.fromJson({
        'id': 'EC-090750',
        'codigo': '090750',
        'nombre': 'Eloy Alfaro',
        'tipo': 'parroquia',
        'nivel': 3,
        'hijos': 3,
        'latitud': null,
        'longitud': null,
        'cabecera': true,
      });
      expect(division.cabecera, isTrue);
      expect(division.ruta, isEmpty);
      expect(division.tieneCoordenadas, isFalse);
      expect(division.tipoLegible, 'Parroquia');
    });

    test('lee el detalle con su ruta', () {
      final division = Division.fromJson({
        'id': 'EC-0907',
        'codigo': '0907',
        'nombre': 'Durán',
        'tipo': 'canton',
        'nivel': 2,
        'hijos': 1,
        'latitud': null,
        'longitud': null,
        'pais': 'EC',
        'padre_id': 'EC-09',
        'ruta': [
          {'id': 'EC', 'nombre': 'Ecuador'},
          {'id': 'EC-09', 'nombre': 'Guayas'},
          {'id': 'EC-0907', 'nombre': 'Durán'},
        ],
      });
      expect(division.padreId, 'EC-09');
      expect(division.ruta.map((e) => e.nombre), [
        'Ecuador',
        'Guayas',
        'Durán',
      ]);
      expect(division.tipoLegible, 'Cantón');
    });
  });

  test(
    'Pagina.hayMas es verdadero mientras lo recorrido no llegue al total',
    () {
      Pagina<String> pagina(int numero) =>
          Pagina(datos: const ['a'], pagina: numero, limite: 100, total: 250);
      expect(pagina(1).hayMas, isTrue);
      expect(pagina(2).hayMas, isTrue);
      expect(pagina(3).hayMas, isFalse);
    },
  );
}
