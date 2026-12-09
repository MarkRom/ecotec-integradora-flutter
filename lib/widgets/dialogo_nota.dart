import 'package:material_ui/material_ui.dart';

import '../utils/validadores.dart';

/// Pide la nota de un favorito. Devuelve el texto, vacío si la borró,
/// o null si cancela.
Future<String?> mostrarDialogoNota(BuildContext context, {String? notaActual}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogoNota(notaActual: notaActual),
  );
}

class _DialogoNota extends StatefulWidget {
  const _DialogoNota({this.notaActual});

  final String? notaActual;

  @override
  State<_DialogoNota> createState() => _DialogoNotaState();
}

class _DialogoNotaState extends State<_DialogoNota> {
  final _formulario = GlobalKey<FormState>();
  late final _controlador = TextEditingController(text: widget.notaActual);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _guardar() {
    if (_formulario.currentState!.validate()) {
      Navigator.pop(context, _controlador.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nota del favorito'),
      content: Form(
        key: _formulario,
        child: TextFormField(
          controller: _controlador,
          autofocus: true,
          maxLines: 4,
          maxLength: 200,
          validator: validarNota,
          decoration: const InputDecoration(
            hintText: 'Escribe una nota (opcional)',
            border: OutlineInputBorder(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
