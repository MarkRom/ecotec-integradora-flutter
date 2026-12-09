import 'api_territorial.dart';
import 'cache_local.dart';
import 'clientes_repositorio.dart';
import 'favoritos_repositorio.dart';

/// Los servicios de la app juntos, para pasarlos de pantalla en pantalla
/// por el constructor sin repetir cuatro parámetros.
class Servicios {
  const Servicios({
    required this.api,
    required this.cache,
    required this.favoritos,
    required this.clientes,
  });

  final ApiTerritorial api;
  final CacheLocal cache;
  final FavoritosRepositorio favoritos;
  final ClientesRepositorio clientes;
}
