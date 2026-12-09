import 'package:material_ui/material_ui.dart';

import '../models/favorito.dart';
import '../services/favoritos_repositorio.dart';

/// Estrella que agrega o quita un favorito de la base local.
class BotonFavorito extends StatefulWidget {
  const BotonFavorito({
    super.key,
    required this.repositorio,
    required this.favorito,
  });

  final FavoritosRepositorio repositorio;
  final Favorito favorito;

  @override
  State<BotonFavorito> createState() => _BotonFavoritoState();
}

class _BotonFavoritoState extends State<BotonFavorito> {
  // null mientras consulto la base.
  bool? _esFavorito;

  @override
  void initState() {
    super.initState();
    _consultar();
  }

  Future<void> _consultar() async {
    final existe = await widget.repositorio.existe(widget.favorito.id);
    if (mounted) setState(() => _esFavorito = existe);
  }

  Future<void> _alternar() async {
    final mensajes = ScaffoldMessenger.of(context);
    final eraFavorito = _esFavorito ?? false;
    try {
      if (eraFavorito) {
        await widget.repositorio.eliminar(widget.favorito.id);
      } else {
        await widget.repositorio.agregar(widget.favorito);
      }
    } catch (_) {
      mensajes.showSnackBar(
        const SnackBar(content: Text('No pude guardar el cambio.')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _esFavorito = !eraFavorito);
    mensajes.showSnackBar(
      SnackBar(
        content: Text(
          eraFavorito ? 'Quitado de favoritos.' : 'Guardado en favoritos.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activo = _esFavorito ?? false;
    return IconButton(
      tooltip: activo ? 'Quitar de favoritos' : 'Agregar a favoritos',
      onPressed: _esFavorito == null ? null : _alternar,
      icon: Icon(activo ? Icons.star : Icons.star_border),
    );
  }
}
