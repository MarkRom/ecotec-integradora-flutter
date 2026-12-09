/// La división que eligió la persona en el selector de ubicación.
class Ubicacion {
  const Ubicacion({required this.divisionId, this.codigo, required this.ruta});

  /// Id de la API, por ejemplo `EC-170112`.
  final String divisionId;

  /// Código oficial (INEC en Ecuador).
  final String? codigo;

  /// Sin el país, del nivel más chico al más grande.
  final String ruta;
}
