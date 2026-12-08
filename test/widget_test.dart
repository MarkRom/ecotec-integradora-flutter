// Prueba de widget de la plantilla: WidgetTester arma la app, toca el botón
// y revisa el texto en pantalla.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:explorador_territorial/main.dart';

void main() {
  testWidgets('El contador sube al pulsar +', (WidgetTester tester) async {
    // Armo la app y dibujo el primer cuadro.
    await tester.pumpWidget(const MyApp());

    // Empieza en 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Toco el botón + y dibujo otra vez.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Ahora dice 1.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
