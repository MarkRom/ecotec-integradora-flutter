import 'package:explorador_territorial/widgets/vista_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('VistaError muestra el mensaje y Reintentar llama al callback', (
    tester,
  ) async {
    var reintentos = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VistaError(
            mensaje: 'No hay conexión.',
            alReintentar: () => reintentos++,
          ),
        ),
      ),
    );

    expect(find.text('No hay conexión.'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));

    expect(reintentos, 1);
  });
}
