import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Abre `explorador.db`, la base local de la app.
///
/// Tiene dos tablas: `cache_respuestas`, con la última respuesta de cada URL
/// y su ETag, y `favoritos`. La fábrica y la ruta se pueden cambiar para que
/// las pruebas usen sqflite_common_ffi con una base en memoria.
class BaseDatos {
  static const nombreArchivo = 'explorador.db';
  static const version = 1;

  static Future<Database> abrir({
    DatabaseFactory? fabrica,
    String? ruta,
  }) async {
    final f = fabrica ?? databaseFactory;
    final destino = ruta ?? p.join(await f.getDatabasesPath(), nombreArchivo);
    return f.openDatabase(
      destino,
      options: OpenDatabaseOptions(version: version, onCreate: _crear),
    );
  }

  static Future<void> _crear(Database db, int version) async {
    // La URL completa (con sus parámetros) es la clave de la caché.
    await db.execute('''
      CREATE TABLE cache_respuestas (
        url TEXT PRIMARY KEY,
        cuerpo TEXT,
        etag TEXT,
        guardado INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE favoritos (
        id TEXT PRIMARY KEY,
        tipo TEXT,
        nombre TEXT,
        detalle TEXT,
        nota TEXT,
        creado INTEGER
      )
    ''');
  }
}
