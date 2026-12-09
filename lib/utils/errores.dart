import '../services/api_territorial.dart';

/// El mensaje que ve la persona cuando algo falla.
String mensajeDeError(Object error) {
  if (error is ApiException) return error.mensaje;
  return 'Ocurrió un error inesperado. Inténtalo otra vez.';
}
