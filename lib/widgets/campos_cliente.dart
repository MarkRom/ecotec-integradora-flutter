import 'package:material_ui/material_ui.dart';

import '../utils/validadores.dart';

/// Los campos de texto del formulario de un cliente: nombre, teléfono,
/// calle y referencia. Los controladores son de la pantalla, que lee de ahí al guardar.
class CamposCliente extends StatelessWidget {
  const CamposCliente({
    super.key,
    required this.nombre,
    required this.telefono,
    required this.calle,
    required this.referencia,
  });

  final TextEditingController nombre;
  final TextEditingController telefono;
  final TextEditingController calle;
  final TextEditingController referencia;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: nombre,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Nombre',
            border: OutlineInputBorder(),
          ),
          validator: validarNombreCliente,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: telefono,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Teléfono',
            hintText: '0991234567',
            border: OutlineInputBorder(),
          ),
          validator: validarTelefono,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: calle,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Calle y número',
            border: OutlineInputBorder(),
          ),
          validator: validarCalle,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: referencia,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Referencia (opcional)',
            hintText: 'Casa verde junto a la farmacia',
            border: OutlineInputBorder(),
          ),
          validator: validarReferencia,
        ),
      ],
    );
  }
}
