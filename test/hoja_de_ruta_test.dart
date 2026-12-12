import 'package:explorador_territorial/models/cliente.dart';
import 'package:explorador_territorial/utils/hoja_de_ruta.dart';
import 'package:flutter_test/flutter_test.dart';

Cliente _cliente(
  String nombre, {
  String ruta = 'Iñaquito, Quito, Pichincha',
  String estado = Cliente.porEntregar,
  String? referencia,
  int minuto = 0,
}) {
  final fecha = DateTime(2026, 1, 1, 10, minuto);
  return Cliente(
    nombre: nombre,
    telefono: '0991234567',
    calle: 'Av. Amazonas N34-12',
    referencia: referencia,
    divisionId: 'EC-1',
    ruta: ruta,
    estado: estado,
    creado: fecha,
    actualizado: fecha,
  );
}

void main() {
  group('construirHojaDeRuta', () {
    test('sin clientes avisa que no hay nada pendiente', () {
      expect(construirHojaDeRuta([]), 'No hay entregas pendientes.');
    });

    test('si todos están entregados no hay nada pendiente', () {
      final texto = construirHojaDeRuta([
        _cliente('Ana', estado: Cliente.entregado),
      ]);
      expect(texto, 'No hay entregas pendientes.');
    });

    test('una entrega usa singular y muestra la referencia', () {
      final texto = construirHojaDeRuta([
        _cliente('Ana Pérez', referencia: ' portón verde '),
      ]);
      expect(
        texto,
        '🛵 Hoja de ruta: 1 entrega en 1 zona\n'
        '\n'
        '📍 Iñaquito, Quito (1)\n'
        '1. Ana Pérez · 0991234567\n'
        '   Av. Amazonas N34-12. Referencia: portón verde',
      );
    });

    test('agrupa por zona, ordena las zonas y numera de corrido', () {
      final texto = construirHojaDeRuta([
        _cliente('Luis', ruta: 'Tumbaco, Quito, Pichincha', minuto: 1),
        _cliente('Ana', minuto: 2),
        _cliente('Eva', ruta: 'Tumbaco, Quito, Pichincha', minuto: 3),
      ]);
      expect(texto, contains('3 entregas en 2 zonas'));
      expect(texto.indexOf('Iñaquito'), lessThan(texto.indexOf('Tumbaco')));
      expect(texto, contains('📍 Tumbaco, Quito (2)'));
      expect(texto, contains('1. Ana'));
      expect(texto, contains('2. Luis'));
      expect(texto, contains('3. Eva'));
    });

    test('deja fuera a los entregados', () {
      final texto = construirHojaDeRuta([
        _cliente('Ana'),
        _cliente('Luis', estado: Cliente.entregado),
      ]);
      expect(texto, contains('Ana'));
      expect(texto, isNot(contains('Luis')));
    });

    test('sin referencia no agrega la frase', () {
      final texto = construirHojaDeRuta([_cliente('Ana', referencia: '  ')]);
      expect(texto, isNot(contains('Referencia')));
    });
  });
}
