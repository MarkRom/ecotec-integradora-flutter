import 'package:explorador_territorial/models/cliente.dart';
import 'package:explorador_territorial/utils/busqueda_clientes.dart';
import 'package:flutter_test/flutter_test.dart';

Cliente _cliente(String nombre, String telefono) => Cliente(
  nombre: nombre,
  telefono: telefono,
  calle: 'Av. Amazonas N34-120',
  divisionId: 'EC-170112',
  ruta: 'Iñaquito, Quito, Distrito Metropolitano de Quito, Pichincha',
  creado: DateTime(2026, 12, 1),
  actualizado: DateTime(2026, 12, 1),
);

final _clientes = [
  _cliente('María López', '0991234567'),
  _cliente('José Núñez', '0987654321'),
  _cliente('Ana Torres', '0961112233'),
];

List<String> _nombres(List<Cliente> lista) =>
    lista.map((c) => c.nombre).toList();

void main() {
  test('normalizarTexto quita tildes y mayúsculas', () {
    expect(normalizarTexto('María José NÚÑEZ'), 'maria jose nunez');
  });

  test('sin texto devuelve todos los clientes', () {
    expect(buscarClientes(_clientes, ''), hasLength(3));
    expect(buscarClientes(_clientes, '   '), hasLength(3));
  });

  test('encuentra por nombre sin importar tildes ni mayúsculas', () {
    expect(_nombres(buscarClientes(_clientes, 'maria')), ['María López']);
    expect(_nombres(buscarClientes(_clientes, 'NUÑEZ')), ['José Núñez']);
  });

  test('encuentra por teléfono aunque tenga espacios o guiones', () {
    expect(_nombres(buscarClientes(_clientes, '098 765')), ['José Núñez']);
    expect(_nombres(buscarClientes(_clientes, '096-111')), ['Ana Torres']);
  });

  test('sin coincidencias devuelve una lista vacía', () {
    expect(buscarClientes(_clientes, 'Pedro'), isEmpty);
  });
}
