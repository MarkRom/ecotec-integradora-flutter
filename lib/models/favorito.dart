/// Un favorito guardado en la base local.
///
/// `id` es el de la API (`EC` para un país, `EC-09` para una división), así
/// no hay dos favoritos del mismo lugar. Guardo `nombre` y `detalle` para
/// mostrar la lista sin pedir nada a la red.
class Favorito {
  const Favorito({
    required this.id,
    required this.tipo,
    required this.nombre,
    required this.detalle,
    required this.creado,
    this.nota,
  });

  static const tipoPais = 'pais';
  static const tipoDivision = 'division';

  final String id;

  /// `tipoPais` o `tipoDivision`.
  final String tipo;
  final String nombre;
  final String detalle;
  final String? nota;
  final DateTime creado;

  bool get esPais => tipo == tipoPais;

  Favorito conNota(String? nota) => Favorito(
    id: id,
    tipo: tipo,
    nombre: nombre,
    detalle: detalle,
    creado: creado,
    nota: nota,
  );

  /// La fecha va como milisegundos: SQLite no tiene tipo fecha.
  Map<String, Object?> toMap() => {
    'id': id,
    'tipo': tipo,
    'nombre': nombre,
    'detalle': detalle,
    'nota': nota,
    'creado': creado.millisecondsSinceEpoch,
  };

  factory Favorito.fromMap(Map<String, Object?> mapa) => Favorito(
    id: mapa['id'] as String,
    tipo: mapa['tipo'] as String,
    nombre: mapa['nombre'] as String,
    detalle: mapa['detalle'] as String? ?? '',
    nota: mapa['nota'] as String?,
    creado: DateTime.fromMillisecondsSinceEpoch(mapa['creado'] as int),
  );
}
