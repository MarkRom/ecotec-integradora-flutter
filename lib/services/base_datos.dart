import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Abre `explorador.db`, la base local de la app.
///
/// Tiene tres tablas: `cache_respuestas`, con la última respuesta de cada URL
/// y su ETag, `favoritos` y `clientes`. La fábrica y la ruta se pueden cambiar para que
/// las pruebas usen sqflite_common_ffi con una base en memoria.
class BaseDatos {
  static const nombreArchivo = 'explorador.db';
  static const version = 2;

  static Future<Database> abrir({
    DatabaseFactory? fabrica,
    String? ruta,
  }) async {
    final f = fabrica ?? databaseFactory;
    final destino = ruta ?? p.join(await f.getDatabasesPath(), nombreArchivo);
    return f.openDatabase(
      destino,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: _crear,
        onUpgrade: _actualizar,
      ),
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
    await _crearClientes(db);
  }

  /// La versión 1 solo tenía la caché y los favoritos. Quien ya la instaló
  /// (como mi emulador) no pasa por `onCreate`, así que le agrego la tabla
  /// `clientes` aquí. No borro nada: sus favoritos y su caché siguen.
  static Future<void> _actualizar(
    Database db,
    int versionAnterior,
    int versionNueva,
  ) async {
    if (versionAnterior < 2) await _crearClientes(db);
  }

  /// Las fechas son milisegundos. `ruta` va en texto para verla sin red.
  static Future<void> _crearClientes(Database db) => db.execute('''
    CREATE TABLE clientes (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nombre TEXT NOT NULL,
      telefono TEXT NOT NULL,
      calle TEXT NOT NULL,
      referencia TEXT,
      division_id TEXT NOT NULL,
      codigo TEXT,
      ruta TEXT NOT NULL,
      estado TEXT NOT NULL,
      creado INTEGER NOT NULL,
      actualizado INTEGER NOT NULL
    )
  ''');
}
