import 'package:material_ui/material_ui.dart';

import '../models/pagina.dart';
import '../models/resultado_busqueda.dart';
import 'tarjeta_resultado.dart';
import 'vista_vacia.dart';

/// Los resultados de una búsqueda con su conteo arriba. Va dentro de otro
/// scroll, por eso la lista no se desplaza sola.
class ListaResultados extends StatelessWidget {
  const ListaResultados({
    super.key,
    required this.pagina,
    required this.texto,
    required this.alAbrir,
  });

  final Pagina<ResultadoBusqueda> pagina;

  /// Lo que se buscó, para el mensaje cuando no hay nada.
  final String texto;
  final ValueChanged<ResultadoBusqueda> alAbrir;

  @override
  Widget build(BuildContext context) {
    if (pagina.datos.isEmpty) {
      return VistaVacia(mensaje: 'No encontré nada con "$texto".');
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              pagina.hayMas
                  ? 'Muestro ${pagina.datos.length} de ${pagina.total}. '
                        'Afina la búsqueda o filtra por país.'
                  : '${pagina.total} resultado${pagina.total == 1 ? '' : 's'}',
            ),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: pagina.datos.length,
          itemBuilder: (context, i) => TarjetaResultado(
            resultado: pagina.datos[i],
            alPulsar: () => alAbrir(pagina.datos[i]),
          ),
        ),
      ],
    );
  }
}
