import 'package:sqflite/sqflite.dart';

import '../models/cliente.dart';

/// CRUD de la tabla `clientes`.
class ClientesRepositorio {
  ClientesRepositorio(this._db);

  final Database _db;

  /// Guarda un cliente nuevo y devuelve el id que le dio SQLite.
  Future<int> agregar(Cliente cliente) =>
      _db.insert('clientes', cliente.toMap());

  /// Ordenados por ruta y nombre, así quedan juntos los de la misma zona.
  /// Sin [estado] devuelve todos.
  Future<List<Cliente>> listar({String? estado}) async {
    final filas = await _db.query(
      'clientes',
      where: estado == null ? null : 'estado = ?',
      whereArgs: estado == null ? null : [estado],
      orderBy: 'ruta COLLATE NOCASE, nombre COLLATE NOCASE',
    );
    return filas.map(Cliente.fromMap).toList();
  }

  Future<Cliente?> obtener(int id) async {
    final filas = await _db.query(
      'clientes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return filas.isEmpty ? null : Cliente.fromMap(filas.first);
  }

  /// Reemplaza los datos del cliente. No toca `creado`.
  Future<void> actualizar(Cliente cliente) async {
    final mapa = cliente.toMap()..remove('creado');
    await _db.update(
      'clientes',
      mapa,
      where: 'id = ?',
      whereArgs: [cliente.id],
    );
  }

  Future<void> cambiarEstado(int id, String estado, {DateTime? ahora}) async {
    await _db.update(
      'clientes',
      {
        'estado': estado,
        'actualizado': (ahora ?? DateTime.now()).millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> eliminar(int id) async {
    await _db.delete('clientes', where: 'id = ?', whereArgs: [id]);
  }

  /// Cuántos clientes hay en cada estado. Los estados sin clientes valen 0.
  Future<Map<String, int>> contarPorEstado() async {
    final filas = await _db.rawQuery(
      'SELECT estado, COUNT(*) AS total FROM clientes GROUP BY estado',
    );
    return {
      Cliente.porEntregar: 0,
      Cliente.entregado: 0,
      for (final fila in filas) fila['estado'] as String: fila['total'] as int,
    };
  }
}
