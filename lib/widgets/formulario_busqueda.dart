import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/validadores.dart';

/// Formulario de la búsqueda: el texto, el país opcional y el botón Buscar.
/// La pantalla es dueña de la clave y de los controladores.
class FormularioBusqueda extends StatelessWidget {
  const FormularioBusqueda({
    super.key,
    required this.formulario,
    required this.texto,
    required this.pais,
    required this.alBuscar,
  });

  final GlobalKey<FormState> formulario;
  final TextEditingController texto;
  final TextEditingController pais;
  final VoidCallback alBuscar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Form(
        key: formulario,
        child: Column(
          children: [
            TextFormField(
              controller: texto,
              validator: validarTextoBusqueda,
              textInputAction: TextInputAction.search,
              onFieldSubmitted: (_) => alBuscar(),
              decoration: const InputDecoration(
                labelText: 'Nombre del lugar',
                hintText: 'Por ejemplo: Durán',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: pais,
                    validator: validarCodigoPais,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [LengthLimitingTextInputFormatter(2)],
                    decoration: const InputDecoration(
                      labelText: 'País (opcional)',
                      hintText: 'EC',
                      helperText: 'Código ISO de 2 letras',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: FilledButton(
                    onPressed: alBuscar,
                    child: const Text('Buscar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
