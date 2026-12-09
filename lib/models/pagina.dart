/// Una página de una lista de la API: `{"datos": [...], "pagina", "limite", "total"}`.
class Pagina<T> {
  const Pagina({
    required this.datos,
    required this.pagina,
    required this.limite,
    required this.total,
  });

  final List<T> datos;
  final int pagina;
  final int limite;
  final int total;

  /// Hay más si lo ya recorrido no llega al total.
  bool get hayMas => pagina * limite < total;

  factory Pagina.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) desdeJson,
  ) => Pagina(
    datos: (json['datos'] as List<dynamic>)
        .map((e) => desdeJson(e as Map<String, dynamic>))
        .toList(),
    pagina: (json['pagina'] as num).toInt(),
    limite: (json['limite'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );
}
