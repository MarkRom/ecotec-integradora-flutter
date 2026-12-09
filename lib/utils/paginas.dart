import '../models/pagina.dart';
import '../services/api_territorial.dart';

/// Pide la página 1 y sigue con las demás mientras la API diga que hay más.
/// Sirve para los desplegables, que necesitan la lista entera.
Future<List<T>> cargarTodasLasPaginas<T>(
  Future<Respuesta<Pagina<T>>> Function(int pagina) pedir,
) async {
  final todos = <T>[];
  var pagina = 1;
  while (true) {
    final actual = (await pedir(pagina)).dato;
    todos.addAll(actual.datos);
    if (!actual.hayMas) return todos;
    pagina++;
  }
}
