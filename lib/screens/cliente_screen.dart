import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models/cliente.dart';
import '../services/servicios.dart';
import '../utils/errores.dart';
import '../widgets/acciones_cliente.dart';
import '../widgets/datos_cliente.dart';
import '../widgets/dialogo_confirmacion.dart';
import '../widgets/vista_carga.dart';
import '../widgets/vista_error.dart';
import 'cliente_form_screen.dart';

/// Detalle de un cliente con las acciones de la entrega.
class ClienteScreen extends StatefulWidget {
  const ClienteScreen({
    super.key,
    required this.servicios,
    required this.clienteId,
  });

  final Servicios servicios;
  final int clienteId;

  @override
  State<ClienteScreen> createState() => _ClienteScreenState();
}

class _ClienteScreenState extends State<ClienteScreen> {
  late Future<Cliente?> _cliente = _leer();

  Future<Cliente?> _leer() =>
      widget.servicios.clientes.obtener(widget.clienteId);

  void _recargar() => setState(() => _cliente = _leer());

  Future<void> _cambiarEstado(Cliente cliente) async {
    await widget.servicios.clientes.cambiarEstado(
      cliente.id!,
      cliente.estaEntregado ? Cliente.porEntregar : Cliente.entregado,
    );
    if (mounted) _recargar();
  }

  Future<void> _copiar(Cliente cliente) async {
    await Clipboard.setData(
      ClipboardData(text: cliente.direccionParaCompartir),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Dirección copiada')));
  }

  Future<void> _editar(Cliente cliente) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            ClienteFormScreen(servicios: widget.servicios, cliente: cliente),
      ),
    );
    if (mounted) _recargar();
  }

  Future<void> _eliminar(Cliente cliente) async {
    final confirmado = await mostrarDialogoConfirmacion(
      context,
      titulo: 'Eliminar cliente',
      mensaje: 'Voy a eliminar a ${cliente.nombre}. No se puede deshacer.',
    );
    if (!confirmado) return;
    await widget.servicios.clientes.eliminar(cliente.id!);
    if (mounted) Navigator.pop(context);
  }

  void _compartir(Cliente cliente) {
    SharePlus.instance.share(ShareParams(text: cliente.direccionParaCompartir));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cliente')),
      body: FutureBuilder<Cliente?>(
        future: _cliente,
        builder: (context, instantanea) {
          if (instantanea.hasError) {
            return VistaError(
              mensaje: mensajeDeError(instantanea.error!),
              alReintentar: _recargar,
            );
          }
          if (instantanea.connectionState != ConnectionState.done) {
            return const VistaCarga();
          }
          final cliente = instantanea.data;
          if (cliente == null) {
            return const Center(child: Text('Este cliente ya no existe.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DatosCliente(cliente: cliente),
              const SizedBox(height: 16),
              AccionesCliente(
                entregado: cliente.estaEntregado,
                alCambiarEstado: () => _cambiarEstado(cliente),
                alCompartir: () => _compartir(cliente),
                alCopiar: () => _copiar(cliente),
                alEditar: () => _editar(cliente),
                alEliminar: () => _eliminar(cliente),
              ),
            ],
          );
        },
      ),
    );
  }
}
