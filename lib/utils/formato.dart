/// 18103660 -> "18.103.660". Uso el punto como separador de miles, como en Ecuador.
String formatearNumero(int numero) {
  final digitos = numero.abs().toString();
  final grupos = <String>[];
  for (var fin = digitos.length; fin > 0; fin -= 3) {
    final inicio = fin - 3 < 0 ? 0 : fin - 3;
    grupos.insert(0, digitos.substring(inicio, fin));
  }
  return '${numero < 0 ? '-' : ''}${grupos.join('.')}';
}

/// 2048 -> "2,0 KB". La coma decimal es la de Ecuador.
String formatearBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const unidades = ['KB', 'MB', 'GB'];
  var valor = bytes / 1024;
  var i = 0;
  while (valor >= 1024 && i < unidades.length - 1) {
    valor /= 1024;
    i++;
  }
  return '${valor.toStringAsFixed(1).replaceAll('.', ',')} ${unidades[i]}';
}
