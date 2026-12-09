/// Una fuente de datos con su licencia. Hay que mostrarla por CC BY y ODbL.
class Fuente {
  const Fuente({
    required this.nombre,
    required this.version,
    required this.licencia,
    required this.url,
  });

  final String nombre;
  final String version;
  final String licencia;
  final String url;

  factory Fuente.fromJson(Map<String, dynamic> json) => Fuente(
    nombre: json['nombre'] as String,
    version: json['version'] as String,
    licencia: json['licencia'] as String,
    url: json['url'] as String,
  );

  /// Las tres fuentes que conozco. Las muestro si no hay red para pedir
  /// `/salud`: la atribución no puede depender de la conexión.
  static const conocidas = [
    Fuente(
      nombre: 'INEC, Clasificador Geográfico Estadístico 2026',
      version: 'v2, actualizado al 31-dic-2025',
      licencia: 'CC BY 4.0',
      url: 'https://www.ecuadorencifras.gob.ec/',
    ),
    Fuente(
      nombre: 'Countries States Cities Database',
      version: 'v6.4.0-export.1',
      licencia: 'ODbL 1.0',
      url: 'https://github.com/dr5hn/countries-states-cities-database/tree/v6.4.0-export.1',
    ),
    Fuente(
      nombre:
          'U.S. Census Bureau, Gazetteer Files y Cartographic Boundary Files',
      version: '2025',
      licencia: 'Datos del gobierno federal de EE. UU. (se cita la fuente)',
      url: 'https://www.census.gov/geographies/reference-files/time-series/geo/gazetteer-files.html',
    ),
  ];
}

/// Respuesta de `/salud`: estado de la API y versión de los datos.
class Salud {
  const Salud({
    required this.estado,
    required this.versionDatos,
    required this.generado,
    required this.fuentes,
  });

  final String estado;
  final String versionDatos;
  final DateTime? generado;
  final List<Fuente> fuentes;

  factory Salud.fromJson(Map<String, dynamic> json) => Salud(
    estado: json['estado'] as String,
    versionDatos: json['version_datos'] as String,
    generado: DateTime.tryParse(json['generado'] as String? ?? ''),
    fuentes: (json['fuentes'] as List<dynamic>? ?? const [])
        .map((e) => Fuente.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}
