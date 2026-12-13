import 'package:explorador_territorial/models/cliente.dart';
import 'package:explorador_territorial/widgets/panel_clientes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Cliente _cliente(
  String nombre,
  String divisionId,
  String ruta, {
  String estado = Cliente.porEntregar,
}) => Cliente(
  nombre: nombre,
  telefono: '0991234567',
  calle: 'Calle 1',
  divisionId: divisionId,
  ruta: ruta,
  estado: estado,
  creado: DateTime(2026, 12, 1),
  actualizado: DateTime(2026, 12, 1),
);

const _quito = 'Distrito Metropolitano de Quito, Pichincha';
const _guayaquil = 'Guayaquil, Guayaquil, Guayas';

// Ordenados por ruta, como los entrega el repositorio.
final _clientes = [
  _cliente(
    'José Núñez',
    'EC-170102',
    'Carcelén, Quito, $_quito',
    estado: Cliente.entregado,
  ),
  _cliente('María López', 'EC-170112', 'Iñaquito, Quito, $_quito'),
  _cliente('Carlos Mendoza', 'EC-170112', 'Iñaquito, Quito, $_quito'),
  _cliente('Rosa Mariño', 'EC-090114', 'Ximena, $_guayaquil'),
];

Future<void> _mostrar(
  WidgetTester tester, {
  required List<Cliente> todos,
  int porEntregar = 0,
  String? filtro = Cliente.porEntregar,
  ValueChanged<String?>? alCambiarFiltro,
  ValueChanged<Cliente>? alAbrir,
  VoidCallback? alAgregar,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: PanelClientes(
          todos: todos,
          porEntregar: porEntregar,
          filtro: filtro,
          alCambiarFiltro: alCambiarFiltro ?? (_) {},
          alAbrir: alAbrir ?? (_) {},
          alAgregar: alAgregar ?? () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('sin clientes invita a agregar el primero', (tester) async {
    var agregados = 0;
    await _mostrar(tester, todos: [], alAgregar: () => agregados++);

    expect(
      find.text(
        'Todavía no tienes clientes. '
        'Agrega el primero para armar tus entregas.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Por entregar:'), findsNothing);

    await tester.tap(find.text('Agregar el primer cliente'));

    expect(agregados, 1);
  });

  testWidgets('el resumen cuenta pendientes y zonas sin importar el filtro', (
    tester,
  ) async {
    await _mostrar(
      tester,
      todos: _clientes,
      porEntregar: 3,
      filtro: Cliente.entregado,
    );

    expect(find.text('Por entregar: 3 en 2 zonas'), findsOneWidget);
  });

  testWidgets('sin pendientes el resumen dice ninguno', (tester) async {
    await _mostrar(tester, todos: [_clientes.first], filtro: null);

    expect(find.text('Por entregar: ninguno'), findsOneWidget);
  });

  testWidgets('el filtro Entregados oculta los pendientes', (tester) async {
    await _mostrar(
      tester,
      todos: _clientes,
      porEntregar: 3,
      filtro: Cliente.entregado,
    );

    expect(find.text('José Núñez'), findsOneWidget);
    expect(find.text('María López'), findsNothing);
    expect(find.text('Rosa Mariño'), findsNothing);
  });

  testWidgets('Todos muestra cada cliente bajo su zona', (tester) async {
    await _mostrar(tester, todos: _clientes, porEntregar: 3, filtro: null);

    for (final c in _clientes) {
      expect(find.text(c.nombre), findsOneWidget);
    }
    expect(find.text('Iñaquito, Quito'), findsOneWidget);
    expect(find.text('Ximena, Guayaquil'), findsOneWidget);
  });

  testWidgets('elegir otro estado avisa el filtro nuevo', (tester) async {
    String? elegido = Cliente.porEntregar;
    await _mostrar(
      tester,
      todos: _clientes,
      porEntregar: 3,
      alCambiarFiltro: (filtro) => elegido = filtro,
    );

    await tester.tap(find.text('Entregados'));

    expect(elegido, Cliente.entregado);
  });

  testWidgets('tocar una tarjeta abre ese cliente', (tester) async {
    Cliente? abierto;
    await _mostrar(
      tester,
      todos: _clientes,
      porEntregar: 3,
      alAbrir: (cliente) => abierto = cliente,
    );

    await tester.tap(find.text('María López'));

    expect(abierto?.nombre, 'María López');
  });

  testWidgets('avisa cuando no hay entregas hechas', (tester) async {
    final pendientes = _clientes.where((c) => !c.estaEntregado).toList();
    await _mostrar(
      tester,
      todos: pendientes,
      porEntregar: 3,
      filtro: Cliente.entregado,
    );

    expect(find.text('Todavía no hay entregas hechas.'), findsOneWidget);
  });

  testWidgets('avisa cuando no hay entregas pendientes', (tester) async {
    await _mostrar(tester, todos: [_clientes.first]);

    expect(find.text('No hay entregas pendientes.'), findsOneWidget);
  });
}
