import 'package:material_ui/material_ui.dart';

import '../models/favorito.dart';
import '../services/servicios.dart';
import '../utils/errores.dart';
import '../widgets/dialogo_confirmacion.dart';
import '../widgets/dialogo_nota.dart';
import '../widgets/tarjeta_favorito.dart';
import '../widgets/vista_carga.dart';
import '../widgets/vista_error.dart';
import '../widgets/vista_vacia.dart';
import 'rutas.dart';

/// Favoritos guardados en sqflite: abrir, editar la nota y eliminar.
class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key, required this.servicios});

  final Servicios servicios;

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  late Future<List<Favorito>> _favoritos = _leer();

  Future<List<Favorito>> _leer() => widget.servicios.favoritos.listar();

  void _recargar() => setState(() => _favoritos = _leer());

  Future<void> _abrir(Favorito favorito) async {
    final servicios = widget.servicios;
    if (favorito.esPais) {
      await abrirPais(
        context,
        servicios,
        iso2: favorito.id,
        nombre: favorito.nombre,
      );
    } else {
      await abrirDivision(
        context,
        servicios,
        id: favorito.id,
        nombre: favorito.nombre,
      );
    }
    // Pude quitar el favorito en la pantalla de detalle: la lista se recarga al volver.
    if (mounted) _recargar();
  }

  Future<void> _editarNota(Favorito favorito) async {
    final nota = await mostrarDialogoNota(context, notaActual: favorito.nota);
    if (nota == null) return;
    await widget.servicios.favoritos.actualizarNota(favorito.id, nota);
    if (mounted) _recargar();
  }

  Future<void> _eliminar(Favorito favorito) async {
    final confirmado = await mostrarDialogoConfirmacion(
      context,
      titulo: 'Eliminar favorito',
      mensaje: '¿Quitar "${favorito.nombre}" de tus favoritos?',
    );
    if (!confirmado) return;
    await widget.servicios.favoritos.eliminar(favorito.id);
    if (mounted) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: FutureBuilder<List<Favorito>>(
        future: _favoritos,
        builder: (context, instantanea) {
          if (instantanea.hasError) {
            return VistaError(
              mensaje: mensajeDeError(instantanea.error!),
              alReintentar: _recargar,
            );
          }
          final lista = instantanea.data;
          if (lista == null) return const VistaCarga();
          if (lista.isEmpty) {
            return const VistaVacia(
              mensaje:
                  'Todavía no tienes favoritos. '
                  'Toca la estrella en un país o una división para guardarlo.',
            );
          }
          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, i) => TarjetaFavorito(
              favorito: lista[i],
              alAbrir: () => _abrir(lista[i]),
              alEditarNota: () => _editarNota(lista[i]),
              alEliminar: () => _eliminar(lista[i]),
            ),
          );
        },
      ),
    );
  }
}
