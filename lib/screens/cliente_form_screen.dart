import 'package:material_ui/material_ui.dart';

import '../models/cliente.dart';
import '../models/ubicacion.dart';
import '../services/servicios.dart';
import '../utils/validadores.dart';
import '../widgets/campos_cliente.dart';
import '../widgets/selector_ubicacion.dart';

/// Formulario para crear un cliente o, con [cliente], editarlo.
/// Al guardar cierra con `true`.
class ClienteFormScreen extends StatefulWidget {
  const ClienteFormScreen({super.key, required this.servicios, this.cliente});

  final Servicios servicios;
  final Cliente? cliente;

  @override
  State<ClienteFormScreen> createState() => _ClienteFormScreenState();
}

class _ClienteFormScreenState extends State<ClienteFormScreen> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.cliente?.nombre);
  late final _telefono = TextEditingController(text: widget.cliente?.telefono);
  late final _calle = TextEditingController(text: widget.cliente?.calle);
  late final _referencia = TextEditingController(
    text: widget.cliente?.referencia,
  );
  Ubicacion? _ubicacion;

  // Los errores salen después del primer intento de guardar y desde ahí se
  // revisan en cada cambio.
  bool _intentado = false;
  bool _guardando = false;

  bool get _edita => widget.cliente != null;

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _calle.dispose();
    _referencia.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _intentado = true);
    final estado = _formulario.currentState!;
    if (!estado.validate() || _guardando) return;
    estado.save();
    setState(() => _guardando = true);
    final repositorio = widget.servicios.clientes;
    final ahora = DateTime.now();
    final referencia = _referencia.text.trim();
    final ubicacion = _ubicacion!;
    final datos = Cliente(
      id: widget.cliente?.id,
      nombre: _nombre.text.trim(),
      telefono: limpiarTelefono(_telefono.text),
      calle: _calle.text.trim(),
      referencia: referencia.isEmpty ? null : referencia,
      divisionId: ubicacion.divisionId,
      codigo: ubicacion.codigo,
      ruta: ubicacion.ruta,
      estado: widget.cliente?.estado ?? Cliente.porEntregar,
      creado: widget.cliente?.creado ?? ahora,
      actualizado: ahora,
    );
    try {
      if (_edita) {
        await repositorio.actualizar(datos);
      } else {
        await repositorio.agregar(datos);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pude guardar el cliente. Inténtalo otra vez.'),
        ),
      );
      return;
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final cliente = widget.cliente;
    return Scaffold(
      appBar: AppBar(title: Text(_edita ? 'Editar cliente' : 'Nuevo cliente')),
      body: Form(
        key: _formulario,
        autovalidateMode: _intentado
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CamposCliente(
              nombre: _nombre,
              telefono: _telefono,
              calle: _calle,
              referencia: _referencia,
            ),
            const SizedBox(height: 24),
            Text('Ubicación', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SelectorUbicacion(
              api: widget.servicios.api,
              inicial: cliente == null
                  ? null
                  : Ubicacion(
                      divisionId: cliente.divisionId,
                      codigo: cliente.codigo,
                      ruta: cliente.ruta,
                    ),
              onSaved: (valor) => _ubicacion = valor,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: const Icon(Icons.save),
              label: Text(_edita ? 'Guardar cambios' : 'Guardar cliente'),
            ),
          ],
        ),
      ),
    );
  }
}
