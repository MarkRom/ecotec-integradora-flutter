import 'package:material_ui/material_ui.dart';

import '../services/api_territorial.dart';
import '../utils/errores.dart';
import 'aviso_sin_red.dart';
import 'vista_carga.dart';
import 'vista_error.dart';

/// Espera una consulta a la API y muestra carga, error con reintento o el dato.
/// Si el dato salió de la caché por falta de red, agrega el aviso.
class VistaFuturo<T> extends StatelessWidget {
  const VistaFuturo({
    super.key,
    required this.futuro,
    required this.constructor,
    required this.alReintentar,
  });

  final Future<Respuesta<T>> futuro;
  final Widget Function(BuildContext context, T dato) constructor;
  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Respuesta<T>>(
      future: futuro,
      builder: (context, instantanea) {
        if (instantanea.hasError) {
          return VistaError(
            mensaje: mensajeDeError(instantanea.error!),
            alReintentar: alReintentar,
          );
        }
        final respuesta = instantanea.data;
        if (respuesta == null) return const VistaCarga();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (respuesta.sinRed) const AvisoSinRed(),
            constructor(context, respuesta.dato),
          ],
        );
      },
    );
  }
}
