/// Reglas de los formularios. Devuelven el mensaje de error o null si es válido.
library;

/// Texto de búsqueda: obligatorio, de 2 a 60 caracteres y con al menos una letra.
/// Son los límites de la API; así no gasto una petición que va a fallar.
String? validarTextoBusqueda(String? valor) {
  final texto = (valor ?? '').trim();
  if (texto.isEmpty) return 'Escribe lo que quieres buscar.';
  if (texto.length < 2) return 'Escribe al menos 2 caracteres.';
  if (texto.length > 60) return 'Escribe como máximo 60 caracteres.';
  if (!RegExp(r'\p{L}', unicode: true).hasMatch(texto)) {
    return 'Incluye al menos una letra.';
  }
  return null;
}

/// Filtro de país: es opcional, pero si lo escribes debe ser un código ISO de 2 letras.
String? validarCodigoPais(String? valor) {
  final texto = (valor ?? '').trim();
  if (texto.isEmpty) return null;
  if (!RegExp(r'^[A-Za-z]{2}$').hasMatch(texto)) {
    return 'Usa el código ISO de 2 letras, por ejemplo EC.';
  }
  return null;
}

/// Nota de un favorito: puede quedar vacía; máximo 200 caracteres.
String? validarNota(String? valor) {
  if ((valor ?? '').trim().length > 200) {
    return 'La nota admite hasta 200 caracteres.';
  }
  return null;
}

/// Nombre del cliente: obligatorio, de 3 a 60 caracteres.
String? validarNombreCliente(String? valor) {
  final texto = (valor ?? '').trim();
  if (texto.isEmpty) return 'Escribe el nombre del cliente.';
  if (texto.length < 3) return 'Escribe al menos 3 caracteres.';
  if (texto.length > 60) return 'Escribe como máximo 60 caracteres.';
  return null;
}

/// Quita los espacios y guiones que la gente escribe entre los dígitos.
String limpiarTelefono(String valor) => valor.replaceAll(RegExp(r'[\s-]'), '');

/// Celular de Ecuador: 10 dígitos que empiezan con 09. Acepta espacios y guiones.
String? validarTelefono(String? valor) {
  final texto = limpiarTelefono(valor ?? '');
  if (texto.isEmpty) return 'Escribe el teléfono del cliente.';
  if (!RegExp(r'^09\d{8}$').hasMatch(texto)) {
    return 'Escribe un celular de 10 dígitos que empiece con 09.';
  }
  return null;
}

/// Calle y número: obligatoria, de 5 a 120 caracteres.
String? validarCalle(String? valor) {
  final texto = (valor ?? '').trim();
  if (texto.isEmpty) return 'Escribe la calle y el número.';
  if (texto.length < 5) return 'Escribe al menos 5 caracteres.';
  if (texto.length > 120) return 'Escribe como máximo 120 caracteres.';
  return null;
}

/// Referencia de la dirección: puede quedar vacía; máximo 200 caracteres.
String? validarReferencia(String? valor) {
  if ((valor ?? '').trim().length > 200) {
    return 'La referencia admite hasta 200 caracteres.';
  }
  return null;
}
