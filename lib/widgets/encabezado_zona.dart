import 'package:material_ui/material_ui.dart';

/// Encabezado de un grupo de la lista: la zona y cuántos clientes tiene.
class EncabezadoZona extends StatelessWidget {
  const EncabezadoZona({super.key, required this.zona, required this.total});

  final String zona;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Row(
          children: [
            Icon(
              Icons.place_outlined,
              size: 18,
              color: tema.colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Expanded(child: Text(zona, style: tema.textTheme.titleSmall)),
            Text(
              total == 1 ? '1 cliente' : '$total clientes',
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
