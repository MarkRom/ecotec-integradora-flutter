import '../models/cliente.dart';
import 'validadores.dart';

const _conTilde = 'áéíóúüñ';
const _sinTilde = 'aeiouun';

/// Minúsculas y sin tildes, para que "maria" encuentre a "María".
String normalizarTexto(String texto) {
  final minusculas = texto.toLowerCase();
  final salida = StringBuffer();
  for (final letra in minusculas.split('')) {
    final i = _conTilde.indexOf(letra);
    salida.write(i == -1 ? letra : _sinTilde[i]);
  }
  return salida.toString();
}

/// Los clientes cuyo nombre contiene el texto o cuyo teléfono contiene los
/// dígitos escritos. Con el texto vacío devuelve la lista completa.
List<Cliente> buscarClientes(List<Cliente> clientes, String texto) {
  final consulta = normalizarTexto(texto.trim());
  if (consulta.isEmpty) return clientes;
  final digitos = limpiarTelefono(consulta);
  final esTelefono = RegExp(r'^\d+$').hasMatch(digitos);
  return clientes
      .where(
        (c) =>
            normalizarTexto(c.nombre).contains(consulta) ||
            (esTelefono && c.telefono.contains(digitos)),
      )
      .toList();
}
