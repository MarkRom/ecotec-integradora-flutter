import 'package:explorador_territorial/models/cliente.dart';
import 'package:flutter_test/flutter_test.dart';

Cliente _cliente({String? referencia}) => Cliente(
  id: 7,
  nombre: 'María López',
  telefono: '0991234567',
  calle: 'Av. Amazonas N34-120',
  referencia: referencia,
  divisionId: 'EC-170112',
  codigo: '170112',
  ruta: 'Iñaquito, Quito, Distrito Metropolitano de Quito, Pichincha',
  creado: DateTime(2026, 12, 1, 10),
  actualizado: DateTime(2026, 12, 2, 11),
);

void main() {
  test('toMap y fromMap devuelven el mismo cliente', () {
    final original = _cliente(referencia: 'casa verde');

    final copia = Cliente.fromMap(original.toMap());

    expect(copia.id, 7);
    expect(copia.nombre, 'María López');
    expect(copia.divisionId, 'EC-170112');
    expect(copia.codigo, '170112');
    expect(copia.estado, Cliente.porEntregar);
    expect(copia.creado, DateTime(2026, 12, 1, 10));
    expect(copia.actualizado, DateTime(2026, 12, 2, 11));
    expect(copia.toMap(), original.toMap());
  });

  test('toMap sin id deja que SQLite lo asigne', () {
    final nuevo = Cliente(
      nombre: 'A',
      telefono: '0991234567',
      calle: 'Calle 1',
      divisionId: 'EC-09',
      ruta: 'Guayas',
      creado: DateTime(2026),
      actualizado: DateTime(2026),
    );

    expect(nuevo.toMap().containsKey('id'), isFalse);
  });

  test('direccionParaCompartir con referencia', () {
    expect(
      _cliente(referencia: 'casa verde junto a la farmacia')
          .direccionParaCompartir,
      'María López, 0991234567\n'
      'Av. Amazonas N34-120. Referencia: casa verde junto a la farmacia\n'
      'Iñaquito, Quito, Distrito Metropolitano de Quito, Pichincha',
    );
  });

  test('direccionParaCompartir sin referencia no deja la línea', () {
    final texto = _cliente().direccionParaCompartir;

    expect(texto, isNot(contains('Referencia')));
    expect(
      texto,
      'María López, 0991234567\n'
      'Av. Amazonas N34-120\n'
      'Iñaquito, Quito, Distrito Metropolitano de Quito, Pichincha',
    );
  });

  test('la zona son los dos primeros elementos de la ruta', () {
    expect(_cliente().zona, 'Iñaquito, Quito');
    expect(_cliente().copyWith(ruta: 'Adjuntas').zona, 'Adjuntas');
  });

  test('copyWith puede borrar la referencia', () {
    final con = _cliente(referencia: 'casa verde');

    expect(con.copyWith(borrarReferencia: true).referencia, isNull);
    expect(con.copyWith(nombre: 'Ana').referencia, 'casa verde');
  });
}
