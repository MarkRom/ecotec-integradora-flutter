/// Un resultado de `/buscar`. Puede ser un país (nivel 0) o una división.
class ResultadoBusqueda {
  const ResultadoBusqueda({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.nivel,
    required this.pais,
    required this.ruta,
  });

  final String id;
  final String nombre;
  final String tipo;
  final int nivel;
  final String pais;

  /// Ya viene armada por la API: "Ecuador › Guayas › Durán".
  final String ruta;

  bool get esPais => nivel == 0;

  factory ResultadoBusqueda.fromJson(Map<String, dynamic> json) =>
      ResultadoBusqueda(
        id: json['id'] as String,
        nombre: json['nombre'] as String,
        tipo: json['tipo'] as String,
        nivel: (json['nivel'] as num).toInt(),
        pais: json['pais'] as String,
        ruta: json['ruta'] as String,
      );
}
