import 'package:sqflite/sqflite.dart';

import '../models/favorito.dart';

/// CRUD de la tabla `favoritos`.
class FavoritosRepositorio {
  FavoritosRepositorio(this._db);

  final Database _db;

  /// Agrega un favorito. Si el id ya existe, lo reemplaza.
  Future<void> agregar(Favorito favorito) async {
    await _db.insert(
      'favoritos',
      favorito.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Los más recientes primero.
  Future<List<Favorito>> listar() async {
    final filas = await _db.query('favoritos', orderBy: 'creado DESC');
    return filas.map(Favorito.fromMap).toList();
  }

  Future<Favorito?> obtener(String id) async {
    final filas = await _db.query(
      'favoritos',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return filas.isEmpty ? null : Favorito.fromMap(filas.first);
  }

  Future<bool> existe(String id) async => await obtener(id) != null;

  /// Cambia la nota. Una nota vacía la deja en null.
  Future<void> actualizarNota(String id, String? nota) async {
    final limpia = (nota == null || nota.trim().isEmpty) ? null : nota.trim();
    await _db.update(
      'favoritos',
      {'nota': limpia},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> eliminar(String id) async {
    await _db.delete('favoritos', where: 'id = ?', whereArgs: [id]);
  }
}
