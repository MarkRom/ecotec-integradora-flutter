import 'package:explorador_territorial/models/favorito.dart';
import 'package:explorador_territorial/services/base_datos.dart';
import 'package:explorador_territorial/services/favoritos_repositorio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Favorito _favorito(String id, DateTime creado) => Favorito(
  id: id,
  tipo: Favorito.tipoDivision,
  nombre: 'Lugar $id',
  detalle: 'Ecuador › $id',
  creado: creado,
);

void main() {
  sqfliteFfiInit();

  late Database db;
  late FavoritosRepositorio repositorio;

  setUp(() async {
    db = await BaseDatos.abrir(
      fabrica: databaseFactoryFfi,
      ruta: inMemoryDatabasePath,
    );
    repositorio = FavoritosRepositorio(db);
  });

  tearDown(() => db.close());

  test('agregar, obtener y existe', () async {
    expect(await repositorio.existe('EC-09'), isFalse);

    await repositorio.agregar(_favorito('EC-09', DateTime(2026, 12, 1)));

    expect(await repositorio.existe('EC-09'), isTrue);
    final guardado = await repositorio.obtener('EC-09');
    expect(guardado!.nombre, 'Lugar EC-09');
    expect(guardado.nota, isNull);
    expect(guardado.creado, DateTime(2026, 12, 1));
  });

  test('listar devuelve los más recientes primero', () async {
    await repositorio.agregar(_favorito('A', DateTime(2026, 12, 1)));
    await repositorio.agregar(_favorito('B', DateTime(2026, 12, 3)));
    await repositorio.agregar(_favorito('C', DateTime(2026, 12, 2)));

    final lista = await repositorio.listar();

    expect(lista.map((f) => f.id), ['B', 'C', 'A']);
  });

  test('actualizarNota guarda la nota y una nota vacía la borra', () async {
    await repositorio.agregar(_favorito('EC-09', DateTime(2026, 12, 1)));

    await repositorio.actualizarNota('EC-09', 'Visitar en feriado');
    expect((await repositorio.obtener('EC-09'))!.nota, 'Visitar en feriado');

    await repositorio.actualizarNota('EC-09', '   ');
    expect((await repositorio.obtener('EC-09'))!.nota, isNull);
  });

  test('eliminar quita el favorito', () async {
    await repositorio.agregar(_favorito('EC-09', DateTime(2026, 12, 1)));

    await repositorio.eliminar('EC-09');

    expect(await repositorio.existe('EC-09'), isFalse);
    expect(await repositorio.listar(), isEmpty);
  });
}
