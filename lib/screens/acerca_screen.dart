import 'package:material_ui/material_ui.dart';

import '../models/fuente.dart';
import '../services/cache_local.dart';
import '../services/servicios.dart';
import '../widgets/presentacion_app.dart';
import '../widgets/seccion_cache.dart';
import '../widgets/seccion_datos.dart';

/// Fuentes de datos con su licencia, versión de los datos y estado de la caché.
class AcercaScreen extends StatefulWidget {
  const AcercaScreen({super.key, required this.servicios});

  final Servicios servicios;

  @override
  State<AcercaScreen> createState() => _AcercaScreenState();
}

class _AcercaScreenState extends State<AcercaScreen> {
  late final Future<Salud?> _salud = _pedirSalud();
  late Future<EstadisticasCache> _estadisticas = widget.servicios.cache
      .estadisticas();

  /// Si no hay red ni copia devuelvo null: las fuentes se muestran igual.
  Future<Salud?> _pedirSalud() async {
    try {
      return (await widget.servicios.api.salud()).dato;
    } catch (_) {
      return null;
    }
  }

  Future<void> _vaciar() async {
    final mensajes = ScaffoldMessenger.of(context);
    await widget.servicios.cache.vaciar();
    if (!mounted) return;
    setState(() => _estadisticas = widget.servicios.cache.estadisticas());
    mensajes.showSnackBar(const SnackBar(content: Text('Caché vaciada.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PresentacionApp(),
          const SizedBox(height: 20),
          SeccionDatos(salud: _salud),
          const SizedBox(height: 20),
          SeccionCache(estadisticas: _estadisticas, alVaciar: _vaciar),
        ],
      ),
    );
  }
}
