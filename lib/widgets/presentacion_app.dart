import 'package:material_ui/material_ui.dart';

/// El nombre de la app y para qué sirve el explorador, al inicio de Acerca de.
class PresentacionApp extends StatelessWidget {
  const PresentacionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explorador territorial',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        const Text(
          'Países y sus divisiones: provincias, cantones y parroquias en '
          'Ecuador; estados, condados y ciudades en Estados Unidos; estados '
          'y ciudades en el resto. Actividad integradora de Programación '
          'para Dispositivos Móviles, ECOTEC.',
        ),
      ],
    );
  }
}
