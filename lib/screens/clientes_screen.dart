import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models/cliente.dart';
import '../services/servicios.dart';
import '../utils/errores.dart';
import '../utils/hoja_de_ruta.dart';
import '../widgets/boton_abrir_pantalla.dart';
import '../widgets/panel_clientes.dart';
import '../widgets/vista_carga.dart';
import '../widgets/vista_error.dart';
import 'acerca_screen.dart';
import 'cliente_form_screen.dart';
import 'cliente_screen.dart';

/// Lo que lee la pantalla de la base en cada carga.
class _Datos {
  const _Datos(this.todos, this.conteo);

  final List<Cliente> todos;
  final Map<String, int> conteo;
}

/// Pantalla principal: los clientes agrupados por zona de entrega.
class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key, required this.servicios});

  final Servicios servicios;

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  late Future<_Datos> _datos = _leer();

  // Null muestra todos.
  String? _filtro = Cliente.porEntregar;

  Future<_Datos> _leer() async {
    final repositorio = widget.servicios.clientes;
    final todos = await repositorio.listar();
    return _Datos(todos, await repositorio.contarPorEstado());
  }
  
  void _recargar() {
    setState(() => _datos = _leer());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lista de clientes actualizada'),
        duration: Duration(seconds: 2),
      ),
    );
  }
  /// Abre otra pantalla y, al volver, recarga: pude crear, editar o borrar.
  Future<void> _ir(Widget pantalla) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => pantalla),
    );
    if (mounted) _recargar();
  }

  void _nuevo() => _ir(ClienteFormScreen(servicios: widget.servicios));

  void _abrir(Cliente cliente) =>
      _ir(ClienteScreen(servicios: widget.servicios, clienteId: cliente.id!));

  /// Comparte el texto con todas las entregas pendientes, agrupadas por zona.
  Future<void> _compartirHojaDeRuta() async {
    try {
      final todos = await widget.servicios.clientes.listar();
      await SharePlus.instance.share(
        ShareParams(text: construirHojaDeRuta(todos)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensajeDeError(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes y entregas'),
        actions: [
          IconButton(
            tooltip: 'Compartir hoja de ruta',
            icon: const Icon(Icons.route),
            onPressed: _compartirHojaDeRuta,
          ),
          IconButton(
            tooltip: 'Actualizar clientes',
            onPressed: _recargar,
            icon: const Icon(Icons.refresh),
          ),
          BotonAbrirPantalla(
            tooltip: 'Acerca de',
            icono: Icons.info_outline,
            destino: (_) => AcercaScreen(servicios: widget.servicios),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nuevo,
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo cliente'),
      ),
      body: FutureBuilder<_Datos>(
        future: _datos,
        builder: (context, instantanea) {
          if (instantanea.hasError) {
            return VistaError(
              mensaje: mensajeDeError(instantanea.error!),
              alReintentar: _recargar,
            );
          }
          final datos = instantanea.data;
          if (datos == null) return const VistaCarga();
          return PanelClientes(
            todos: datos.todos,
            porEntregar: datos.conteo[Cliente.porEntregar] ?? 0,
            filtro: _filtro,
            alCambiarFiltro: (filtro) => setState(() => _filtro = filtro),
            alAbrir: _abrir,
            alAgregar: _nuevo,
          );
        },
      ),
    );
  }
}
