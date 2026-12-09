import 'package:material_ui/material_ui.dart';

import '../models/division.dart';
import '../models/favorito.dart';
import '../services/favoritos_repositorio.dart';
import 'boton_favorito.dart';
import 'fila_dato.dart';
import 'migas_ruta.dart';

/// Ficha de una división: ruta, datos y botón de favorito.
class DetalleDivision extends StatelessWidget {
  const DetalleDivision({
    super.key,
    required this.division,
    required this.favoritos,
  });

  final Division division;
  final FavoritosRepositorio favoritos;

  @override
  Widget build(BuildContext context) {
    final ruta = division.ruta.map((e) => e.nombre).join(' › ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: MigasRuta(ruta: division.ruta)),
              BotonFavorito(
                repositorio: favoritos,
                favorito: Favorito(
                  id: division.id,
                  tipo: Favorito.tipoDivision,
                  nombre: division.nombre,
                  detalle: ruta.isEmpty ? division.tipoLegible : ruta,
                  creado: DateTime.now(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilaDato(etiqueta: 'Tipo', valor: division.tipoLegible),
          FilaDato(etiqueta: 'Código', valor: division.codigo),
          if (division.tieneCoordenadas)
            FilaDato(
              etiqueta: 'Coordenadas',
              valor: '${division.latitud}, ${division.longitud}',
            ),
          if (division.cabecera == true)
            const FilaDato(etiqueta: 'Cabecera', valor: 'Cabecera cantonal'),
          const SizedBox(height: 12),
          if (division.hijos > 0)
            Text(
              'Dentro de ${division.nombre} (${division.hijos})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
        ],
      ),
    );
  }
}
