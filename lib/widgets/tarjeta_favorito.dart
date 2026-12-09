import 'package:material_ui/material_ui.dart';

import '../models/favorito.dart';

/// Lo que se puede hacer desde el menú de la tarjeta.
enum AccionFavorito { nota, eliminar }

/// Un favorito en la lista: abre el detalle y ofrece editar la nota o eliminarlo.
class TarjetaFavorito extends StatelessWidget {
  const TarjetaFavorito({
    super.key,
    required this.favorito,
    required this.alAbrir,
    required this.alEditarNota,
    required this.alEliminar,
  });

  final Favorito favorito;
  final VoidCallback alAbrir;
  final VoidCallback alEditarNota;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    final nota = favorito.nota;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Icon(favorito.esPais ? Icons.public : Icons.place_outlined),
        title: Text(favorito.nombre),
        subtitle: Text(
          nota == null ? favorito.detalle : '${favorito.detalle}\nNota: $nota',
        ),
        isThreeLine: nota != null,
        onTap: alAbrir,
        trailing: PopupMenuButton<AccionFavorito>(
          tooltip: 'Más opciones',
          onSelected: (accion) => switch (accion) {
            AccionFavorito.nota => alEditarNota(),
            AccionFavorito.eliminar => alEliminar(),
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: AccionFavorito.nota,
              child: Text('Editar nota'),
            ),
            PopupMenuItem(
              value: AccionFavorito.eliminar,
              child: Text('Eliminar'),
            ),
          ],
        ),
      ),
    );
  }
}
