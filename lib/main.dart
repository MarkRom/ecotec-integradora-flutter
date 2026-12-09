import 'package:material_ui/material_ui.dart';

import 'screens/principal_screen.dart';
import 'services/api_territorial.dart';
import 'services/base_datos.dart';
import 'services/cache_local.dart';
import 'services/clientes_repositorio.dart';
import 'services/favoritos_repositorio.dart';
import 'services/servicios.dart';

Future<void> main() async {
  // Abro la base antes de dibujar: la caché, los favoritos y los clientes la necesitan.
  WidgetsFlutterBinding.ensureInitialized();
  final db = await BaseDatos.abrir();
  final cache = CacheLocal(db);
  runApp(
    ExploradorApp(
      servicios: Servicios(
        api: ApiTerritorial(cache: cache),
        cache: cache,
        favoritos: FavoritosRepositorio(db),
        clientes: ClientesRepositorio(db),
      ),
    ),
  );
}

class ExploradorApp extends StatelessWidget {
  const ExploradorApp({super.key, required this.servicios});

  final Servicios servicios;

  @override
  Widget build(BuildContext context) {
    const semilla = Colors.teal;
    return MaterialApp(
      title: 'Clientes y entregas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: semilla),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: semilla,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: PrincipalScreen(servicios: servicios),
    );
  }
}
