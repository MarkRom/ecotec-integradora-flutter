import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Este widget es la raíz de la app.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Explorador territorial',
      theme: ThemeData(
        // Color base del tema. Con "hot reload" el cambio se ve sin reiniciar
        // la app y el contador no vuelve a cero.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Contador de ejemplo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // Pantalla de inicio. Es StatefulWidget porque el contador cambia; el
  // estado vive en _MyHomePageState y aquí solo queda el título que llega
  // desde MyApp.
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    // setState avisa a Flutter que el estado cambió y vuelve a llamar a build.
    // Sin setState el número cambia pero la pantalla no se entera.
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // build corre otra vez en cada setState.
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        // Column pone sus hijos uno debajo del otro; mainAxisAlignment los
        // centra en vertical.
        child: Column(
          mainAxisAlignment: .center,
          children: [
            const Text('Veces que pulsaste el botón:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Sumar',
        child: const Icon(Icons.add),
      ),
    );
  }
}
