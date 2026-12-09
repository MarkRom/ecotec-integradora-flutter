import 'package:sqflite/sqflite.dart';

/// Una respuesta guardada: el cuerpo tal como llegó, su ETag y cuándo la guardé.
class CopiaCache {
  const CopiaCache({
    required this.url,
    required this.cuerpo,
    required this.guardado,
    this.etag,
  });

  final String url;
  final String cuerpo;
  final String? etag;
  final DateTime guardado;
}

/// Filas guardadas y tamaño aproximado de sus cuerpos.
class EstadisticasCache {
  const EstadisticasCache({required this.filas, required this.bytes});

  final int filas;
  final int bytes;
}

/// Lee y escribe `cache_respuestas`. No decide cuándo una copia sirve:
/// eso lo decide `ApiTerritorial`.
class CacheLocal {
  CacheLocal(this._db);

  final Database _db;

  Future<CopiaCache?> leer(String url) async {
    final filas = await _db.query(
      'cache_respuestas',
      where: 'url = ?',
      whereArgs: [url],
      limit: 1,
    );
    if (filas.isEmpty) return null;
    final fila = filas.first;
    return CopiaCache(
      url: url,
      cuerpo: fila['cuerpo'] as String,
      etag: fila['etag'] as String?,
      guardado: DateTime.fromMillisecondsSinceEpoch(fila['guardado'] as int),
    );
  }

  /// Guarda o reemplaza la respuesta de una URL.
  Future<void> guardar({
    required String url,
    required String cuerpo,
    required DateTime guardado,
    String? etag,
  }) async {
    await _db.insert('cache_respuestas', {
      'url': url,
      'cuerpo': cuerpo,
      'etag': etag,
      'guardado': guardado.millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Cuando el servidor contesta 304 el cuerpo sigue valiendo:
  /// solo muevo la fecha para que cuente otras 24 horas.
  Future<void> marcarRenovada(String url, DateTime ahora) async {
    await _db.update(
      'cache_respuestas',
      {'guardado': ahora.millisecondsSinceEpoch},
      where: 'url = ?',
      whereArgs: [url],
    );
  }

  Future<void> vaciar() async {
    await _db.delete('cache_respuestas');
  }

  Future<EstadisticasCache> estadisticas() async {
    // length() de un TEXT cuenta caracteres; el CAST a BLOB cuenta bytes.
    final filas = await _db.rawQuery(
      'SELECT COUNT(*) AS filas, '
      'COALESCE(SUM(LENGTH(CAST(cuerpo AS BLOB))), 0) AS bytes '
      'FROM cache_respuestas',
    );
    return EstadisticasCache(
      filas: filas.first['filas'] as int,
      bytes: filas.first['bytes'] as int,
    );
  }
}
