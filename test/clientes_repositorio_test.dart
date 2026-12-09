import 'dart:io';

import 'package:explorador_territorial/models/cliente.dart';
import 'package:explorador_territorial/services/base_datos.dart';
import 'package:explorador_territorial/services/clientes_repositorio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Cliente _cliente(String nombre, {String ruta = 'Iñaquito, Quito'}) => Cliente(
  nombre: nombre,
  telefono: '0991234567',
  calle: 'Av. Amazonas N34-120',
  divisionId: 'EC-170112',
  codigo: '170112',
  ruta: ruta,
  creado: DateTime(2026, 12, 1),
  actualizado: DateTime(2026, 12, 1),
);

void main() {
  sqfliteFfiInit();

  group('ClientesRepositorio', () {
    late Database db;
    late ClientesRepositorio repositorio;

    setUp(() async {
      db = await BaseDatos.abrir(
        fabrica: databaseFactoryFfi,
        ruta: inMemoryDatabasePath,
      );
      repositorio = ClientesRepositorio(db);
    });

    tearDown(() => db.close());

    test('agregar devuelve el id y obtener lo lee', () async {
      final id = await repositorio.agregar(_cliente('María'));

      final guardado = await repositorio.obtener(id);

      expect(guardado!.id, id);
      expect(guardado.nombre, 'María');
      expect(guardado.estado, Cliente.porEntregar);
      expect(await repositorio.obtener(id + 1), isNull);
    });

    test('listar ordena por ruta y nombre', () async {
      await repositorio.agregar(_cliente('Zoila', ruta: 'Centro, Quito'));
      await repositorio.agregar(_cliente('Luis', ruta: 'Centro, Quito'));
      await repositorio.agregar(_cliente('Ana', ruta: 'Zámbiza, Quito'));

      final lista = await repositorio.listar();

      expect(lista.map((c) => c.nombre), ['Luis', 'Zoila', 'Ana']);
    });

    test('cambiarEstado y el filtro por estado', () async {
      final a = await repositorio.agregar(_cliente('Ana'));
      await repositorio.agregar(_cliente('Beto'));

      await repositorio.cambiarEstado(
        a,
        Cliente.entregado,
        ahora: DateTime(2026, 12, 5),
      );

      final entregados = await repositorio.listar(estado: Cliente.entregado);
      expect(entregados.map((c) => c.nombre), ['Ana']);
      expect(entregados.single.actualizado, DateTime(2026, 12, 5));
      final pendientes = await repositorio.listar(estado: Cliente.porEntregar);
      expect(pendientes.map((c) => c.nombre), ['Beto']);
      expect(await repositorio.listar(), hasLength(2));
      expect(await repositorio.contarPorEstado(), {
        Cliente.porEntregar: 1,
        Cliente.entregado: 1,
      });
    });

    test(
      'actualizar cambia los datos y conserva la fecha de creación',
      () async {
        final id = await repositorio.agregar(_cliente('Ana'));
        final original = (await repositorio.obtener(id))!;

        await repositorio.actualizar(
          original.copyWith(
            nombre: 'Ana María',
            referencia: 'portón negro',
            creado: DateTime(2030),
            actualizado: DateTime(2026, 12, 6),
          ),
        );

        final nuevo = (await repositorio.obtener(id))!;
        expect(nuevo.nombre, 'Ana María');
        expect(nuevo.referencia, 'portón negro');
        expect(nuevo.creado, DateTime(2026, 12, 1));
        expect(nuevo.actualizado, DateTime(2026, 12, 6));
      },
    );

    test('eliminar quita al cliente', () async {
      final id = await repositorio.agregar(_cliente('Ana'));

      await repositorio.eliminar(id);

      expect(await repositorio.obtener(id), isNull);
      expect(await repositorio.contarPorEstado(), {
        Cliente.porEntregar: 0,
        Cliente.entregado: 0,
      });
    });
  });

  group('migración de la versión 1 a la 2', () {
    late Directory carpeta;

    setUp(() => carpeta = Directory.systemTemp.createTempSync('bd_v1_'));
    tearDown(() => carpeta.deleteSync(recursive: true));

    test('conserva lo anterior y agrega la tabla clientes', () async {
      final ruta = p.join(carpeta.path, 'explorador.db');
      // Una base como la que dejó la versión 1: caché y favoritos, sin clientes.
      final vieja = await databaseFactoryFfi.openDatabase(
        ruta,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute(
              'CREATE TABLE cache_respuestas (url TEXT PRIMARY KEY, cuerpo TEXT, etag TEXT, guardado INTEGER)',
            );
            await db.execute(
              'CREATE TABLE favoritos (id TEXT PRIMARY KEY, tipo TEXT, nombre TEXT, detalle TEXT, nota TEXT, creado INTEGER)',
            );
            await db.insert('favoritos', {
              'id': 'EC',
              'tipo': 'pais',
              'nombre': 'Ecuador',
              'detalle': '',
              'creado': 1,
            });
          },
        ),
      );
      expect(
        await vieja.rawQuery(
          "SELECT name FROM sqlite_master WHERE name = 'clientes'",
        ),
        isEmpty,
      );
      await vieja.close();

      final db = await BaseDatos.abrir(fabrica: databaseFactoryFfi, ruta: ruta);
      addTearDown(db.close);

      expect(await db.getVersion(), 2);
      expect(
        await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE name = 'clientes'",
        ),
        hasLength(1),
      );
      expect(await db.query('favoritos'), hasLength(1));
      final id = await ClientesRepositorio(db).agregar(_cliente('Ana'));
      expect(id, 1);
    });
  });
}
