import '../models/cliente.dart';

/// Arma el texto con todas las entregas pendientes, agrupadas por zona,
/// para mandárselo de una vez al motorizado. Los entregados no entran.
///
/// Las zonas van en orden alfabético y, dentro de cada una, los clientes en
/// el orden en que se crearon. La numeración sigue de una zona a la otra.
String construirHojaDeRuta(List<Cliente> clientes) {
  final pendientes = clientes.where((c) => !c.estaEntregado).toList()
    ..sort((a, b) => a.creado.compareTo(b.creado));
  if (pendientes.isEmpty) return 'No hay entregas pendientes.';

  final porZona = <String, List<Cliente>>{};
  for (final cliente in pendientes) {
    porZona.putIfAbsent(cliente.zona, () => []).add(cliente);
  }
  final zonas = porZona.keys.toList()..sort();

  final total = pendientes.length;
  final lineas = <String>[
    '🛵 Hoja de ruta: $total ${total == 1 ? 'entrega' : 'entregas'} '
        'en ${zonas.length} ${zonas.length == 1 ? 'zona' : 'zonas'}',
  ];
  var numero = 1;
  for (final zona in zonas) {
    final deLaZona = porZona[zona]!;
    lineas
      ..add('')
      ..add('📍 $zona (${deLaZona.length})');
    for (final cliente in deLaZona) {
      final referencia = (cliente.referencia ?? '').trim();
      lineas
        ..add('$numero. ${cliente.nombre} · ${cliente.telefono}')
        ..add(
          '   ${cliente.calle}'
          '${referencia.isEmpty ? '' : '. Referencia: $referencia'}',
        );
      numero++;
    }
  }
  return lineas.join('\n');
}
