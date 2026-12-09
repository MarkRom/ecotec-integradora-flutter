/// Moneda de un país. Solo viene en el detalle.
class Moneda {
  const Moneda({required this.codigo, required this.nombre, this.simbolo});

  final String codigo;
  final String nombre;
  final String? simbolo;

  factory Moneda.fromJson(Map<String, dynamic> json) => Moneda(
    codigo: json['codigo'] as String,
    nombre: json['nombre'] as String,
    simbolo: json['simbolo'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'codigo': codigo,
    'nombre': nombre,
    'simbolo': simbolo,
  };
}

/// País tal como lo devuelve la API.
///
/// Uso la misma clase para la lista y para el detalle. Los campos que solo
/// trae el detalle son nullable, así una tarjeta de la lista no necesita
/// pedir nada más.
class Pais {
  const Pais({
    required this.iso2,
    required this.iso3,
    required this.nombre,
    required this.bandera,
    required this.divisiones,
    this.capital,
    this.region,
    this.subregion,
    this.poblacion,
    this.nombreNativo,
    this.nombreEn,
    this.moneda,
    this.prefijoTelefonico,
    this.dominio,
    this.latitud,
    this.longitud,
    this.zonasHorarias = const [],
    this.tipoDivision,
  });

  final String iso2;
  final String iso3;
  final String nombre;
  final String bandera;
  final int divisiones;
  final String? capital;
  final String? region;
  final String? subregion;
  final int? poblacion;

  // Solo en el detalle.
  final String? nombreNativo;
  final String? nombreEn;
  final Moneda? moneda;
  final String? prefijoTelefonico;
  final String? dominio;
  final double? latitud;
  final double? longitud;
  final List<String> zonasHorarias;
  final String? tipoDivision;

  /// Nombre en plural del primer nivel: "Provincias", "Municipios" o "Estados".
  String get nivelUnoPlural => switch (tipoDivision) {
    'provincia' => 'Provincias',
    'municipio' => 'Municipios',
    _ => 'Estados',
  };

  factory Pais.fromJson(Map<String, dynamic> json) {
    final moneda = json['moneda'] as Map<String, dynamic>?;
    final zonas = json['zonas_horarias'] as List<dynamic>?;
    return Pais(
      iso2: json['iso2'] as String,
      iso3: json['iso3'] as String,
      nombre: json['nombre'] as String,
      bandera: json['bandera'] as String? ?? '',
      divisiones: (json['divisiones'] as num?)?.toInt() ?? 0,
      capital: json['capital'] as String?,
      region: json['region'] as String?,
      subregion: json['subregion'] as String?,
      poblacion: (json['poblacion'] as num?)?.toInt(),
      nombreNativo: json['nombre_nativo'] as String?,
      nombreEn: json['nombre_en'] as String?,
      moneda: moneda == null ? null : Moneda.fromJson(moneda),
      prefijoTelefonico: json['prefijo_telefonico'] as String?,
      dominio: json['dominio'] as String?,
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
      zonasHorarias: zonas?.cast<String>() ?? const [],
      tipoDivision: json['tipo_division'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'iso2': iso2,
    'iso3': iso3,
    'nombre': nombre,
    'capital': capital,
    'region': region,
    'subregion': subregion,
    'poblacion': poblacion,
    'bandera': bandera,
    'divisiones': divisiones,
    'nombre_nativo': nombreNativo,
    'nombre_en': nombreEn,
    'moneda': moneda?.toJson(),
    'prefijo_telefonico': prefijoTelefonico,
    'dominio': dominio,
    'latitud': latitud,
    'longitud': longitud,
    'zonas_horarias': zonasHorarias,
    'tipo_division': tipoDivision,
  };
}
