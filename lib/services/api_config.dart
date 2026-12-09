/// Dirección de la API. Si cambio de API, cambio esto y `api_territorial.dart`;
/// las pantallas no saben de dónde vienen los datos.
class ApiConfig {
  static const urlBase = 'https://prog-movil.custronix.com/api/territorial/v1';

  /// Una copia guardada de menos de este tiempo se usa sin pedir nada.
  /// Coincide con el `max-age=86400` que manda la API.
  static const vigenciaCache = Duration(hours: 24);

  static const esperaMaxima = Duration(seconds: 15);
}
