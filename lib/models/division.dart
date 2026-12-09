/// Un paso de la ruta que va del país a una división.
class ElementoRuta {
  const ElementoRuta({required this.id, required this.nombre});

  final String id;
  final String nombre;

  factory ElementoRuta.fromJson(Map<String, dynamic> json) =>
      ElementoRuta(id: json['id'] as String, nombre: json['nombre'] as String);

  Map<String, dynamic> toJson() => {'id': id, 'nombre': nombre};
}

/// División territorial: provincia, cantón, parroquia, estado, condado, ciudad...
///
/// Los elementos de una lista no traen `pais`, `padre_id` ni `ruta`; solo el
/// detalle de una división los trae. Por eso son nullable o quedan vacíos.
class Division {
  const Division({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.tipo,
    required this.nivel,
    required this.hijos,
    this.latitud,
    this.longitud,
    this.cabecera,
    this.pais,
    this.padreId,
    this.ruta = const [],
  });

  final String id;
  final String codigo;
  final String nombre;
  final String tipo;
  final int nivel;
  final int hijos;
  final double? latitud;
  final double? longitud;

  /// Solo en parroquias: `true` si es la cabecera cantonal.
  final bool? cabecera;

  // Solo en el detalle.
  final String? pais;
  final String? padreId;
  final List<ElementoRuta> ruta;

  /// El tipo de la API ("parroquia_urbana") escrito para una persona.
  String get tipoLegible => nombreDeTipo(tipo);

  bool get tieneCoordenadas => latitud != null && longitud != null;

  factory Division.fromJson(Map<String, dynamic> json) {
    final ruta = json['ruta'] as List<dynamic>?;
    return Division(
      id: json['id'] as String,
      codigo: json['codigo'] as String,
      nombre: json['nombre'] as String,
      tipo: json['tipo'] as String,
      nivel: (json['nivel'] as num).toInt(),
      hijos: (json['hijos'] as num?)?.toInt() ?? 0,
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
      cabecera: json['cabecera'] as bool?,
      pais: json['pais'] as String?,
      padreId: json['padre_id'] as String?,
      ruta:
          ruta
              ?.map((e) => ElementoRuta.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'codigo': codigo,
    'nombre': nombre,
    'tipo': tipo,
    'nivel': nivel,
    'hijos': hijos,
    'latitud': latitud,
    'longitud': longitud,
    if (cabecera != null) 'cabecera': cabecera,
    if (pais != null) 'pais': pais,
    if (padreId != null) 'padre_id': padreId,
    if (ruta.isNotEmpty) 'ruta': ruta.map((e) => e.toJson()).toList(),
  };
}

/// Escribe un tipo de la API para una persona: `canton` queda "Cantón".
String nombreDeTipo(String tipo) {
  final texto = tipo == 'canton' ? 'cantón' : tipo.replaceAll('_', ' ');
  return texto[0].toUpperCase() + texto.substring(1);
}
