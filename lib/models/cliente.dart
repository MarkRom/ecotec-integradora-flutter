/// Un cliente al que hay que entregarle un pedido.
///
/// Guardo la ubicación como el id de la división de la API (`division_id`),
/// su código oficial y la ruta ya escrita en texto. Con el texto puedo mostrar
/// y compartir la dirección sin pedir nada a la red.
class Cliente {
  const Cliente({
    this.id,
    required this.nombre,
    required this.telefono,
    required this.calle,
    this.referencia,
    required this.divisionId,
    this.codigo,
    required this.ruta,
    this.estado = porEntregar,
    required this.creado,
    required this.actualizado,
  });

  static const porEntregar = 'por_entregar';
  static const entregado = 'entregado';

  /// Null mientras el cliente no se haya guardado: lo asigna SQLite.
  final int? id;
  final String nombre;

  /// Solo dígitos: el formulario quita espacios y guiones antes de guardar.
  final String telefono;
  final String calle;
  final String? referencia;

  /// Id de la división elegida en la API, por ejemplo `EC-170112`.
  final String divisionId;

  /// Código INEC u oficial de esa división.
  final String? codigo;

  /// Del nivel más chico al más grande y sin el país:
  /// "Iñaquito, Quito, Distrito Metropolitano de Quito, Pichincha".
  final String ruta;

  /// `porEntregar` o `entregado`.
  final String estado;
  final DateTime creado;
  final DateTime actualizado;

  bool get estaEntregado => estado == entregado;

  /// Los nombres de la ruta, del más chico al más grande.
  List<String> get nombresDeRuta => ruta.split(', ');

  /// La zona de entrega: los dos primeros elementos de la ruta, que en
  /// Ecuador son la parroquia y el cantón. Una ruta de un solo elemento
  /// (un municipio de Puerto Rico) queda con ese elemento.
  String get zona => nombresDeRuta.take(2).join(', ');

  /// El texto que se manda al motorizado.
  String get direccionParaCompartir {
    final nota = (referencia == null || referencia!.trim().isEmpty)
        ? ''
        : '. Referencia: ${referencia!.trim()}';
    return '$nombre, $telefono\n$calle$nota\n$ruta';
  }

  Cliente copyWith({
    int? id,
    String? nombre,
    String? telefono,
    String? calle,
    String? referencia,
    bool borrarReferencia = false,
    String? divisionId,
    String? codigo,
    String? ruta,
    String? estado,
    DateTime? creado,
    DateTime? actualizado,
  }) => Cliente(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    telefono: telefono ?? this.telefono,
    calle: calle ?? this.calle,
    referencia: borrarReferencia ? null : (referencia ?? this.referencia),
    divisionId: divisionId ?? this.divisionId,
    codigo: codigo ?? this.codigo,
    ruta: ruta ?? this.ruta,
    estado: estado ?? this.estado,
    creado: creado ?? this.creado,
    actualizado: actualizado ?? this.actualizado,
  );

  /// Las fechas van como milisegundos: SQLite no tiene tipo fecha.
  /// Sin `id` no lo incluyo, para que SQLite asigne el siguiente.
  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'nombre': nombre,
    'telefono': telefono,
    'calle': calle,
    'referencia': referencia,
    'division_id': divisionId,
    'codigo': codigo,
    'ruta': ruta,
    'estado': estado,
    'creado': creado.millisecondsSinceEpoch,
    'actualizado': actualizado.millisecondsSinceEpoch,
  };

  factory Cliente.fromMap(Map<String, Object?> mapa) => Cliente(
    id: mapa['id'] as int?,
    nombre: mapa['nombre'] as String,
    telefono: mapa['telefono'] as String,
    calle: mapa['calle'] as String,
    referencia: mapa['referencia'] as String?,
    divisionId: mapa['division_id'] as String,
    codigo: mapa['codigo'] as String?,
    ruta: mapa['ruta'] as String,
    estado: mapa['estado'] as String,
    creado: DateTime.fromMillisecondsSinceEpoch(mapa['creado'] as int),
    actualizado: DateTime.fromMillisecondsSinceEpoch(
      mapa['actualizado'] as int,
    ),
  );
}
