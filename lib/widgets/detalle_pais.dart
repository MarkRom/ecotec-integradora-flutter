import 'package:material_ui/material_ui.dart';

import '../models/favorito.dart';
import '../models/pais.dart';
import '../services/favoritos_repositorio.dart';
import '../utils/formato.dart';
import 'boton_favorito.dart';
import 'fila_dato.dart';

/// Ficha de un país: bandera, datos generales y botón de favorito.
class DetallePais extends StatelessWidget {
  const DetallePais({super.key, required this.pais, required this.favoritos});

  final Pais pais;
  final FavoritosRepositorio favoritos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final moneda = pais.moneda;
    final monedaTexto = moneda == null
        ? null
        : '${moneda.nombre} (${moneda.codigo}'
              '${moneda.simbolo == null ? '' : ', ${moneda.simbolo}'})';
    final nativo = pais.nombreNativo;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(pais.bandera, style: const TextStyle(fontSize: 56)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pais.nombre, style: tema.headlineSmall),
                    if (nativo != null && nativo != pais.nombre)
                      Text(nativo, style: tema.bodyMedium),
                  ],
                ),
              ),
              BotonFavorito(
                repositorio: favoritos,
                favorito: Favorito(
                  id: pais.iso2,
                  tipo: Favorito.tipoPais,
                  nombre: pais.nombre,
                  detalle: [
                    pais.bandera,
                    if (pais.capital != null) pais.capital!,
                  ].join(' '),
                  creado: DateTime.now(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (pais.capital != null)
            FilaDato(etiqueta: 'Capital', valor: pais.capital!),
          if (pais.region != null)
            FilaDato(
              etiqueta: 'Región',
              valor: [pais.region!, ?pais.subregion].join(' · '),
            ),
          if (pais.poblacion != null)
            FilaDato(
              etiqueta: 'Población',
              valor: formatearNumero(pais.poblacion!),
            ),
          if (monedaTexto != null)
            FilaDato(etiqueta: 'Moneda', valor: monedaTexto),
          if (pais.prefijoTelefonico != null)
            FilaDato(etiqueta: 'Prefijo', valor: pais.prefijoTelefonico!),
          if (pais.dominio != null)
            FilaDato(etiqueta: 'Dominio', valor: pais.dominio!),
          if (pais.zonasHorarias.isNotEmpty)
            FilaDato(
              etiqueta: 'Zonas horarias',
              valor: pais.zonasHorarias.join(', '),
            ),
          const SizedBox(height: 12),
          if (pais.divisiones > 0)
            Text(
              '${pais.nivelUnoPlural} (${pais.divisiones})',
              style: tema.titleMedium,
            ),
        ],
      ),
    );
  }
}
