import 'package:material_ui/material_ui.dart';

import '../services/servicios.dart';
import 'division_screen.dart';
import 'pais_screen.dart';

/// Abre el detalle de un país. Devuelve cuando la persona vuelve.
Future<void> abrirPais(
  BuildContext context,
  Servicios servicios, {
  required String iso2,
  required String nombre,
}) {
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          PaisScreen(servicios: servicios, iso2: iso2, nombre: nombre),
    ),
  );
}

/// Abre el detalle de una división. Devuelve cuando la persona vuelve.
Future<void> abrirDivision(
  BuildContext context,
  Servicios servicios, {
  required String id,
  required String nombre,
}) {
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          DivisionScreen(servicios: servicios, id: id, nombre: nombre),
    ),
  );
}
