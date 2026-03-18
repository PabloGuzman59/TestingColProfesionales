/// API Configuration
/// Change API_BASE_URL when deploying to production
/// Emulator: http://10.0.2.2:3000/api
/// Localhost: http://localhost:3000/api
/// Production: https://your-domain.com/api

class ApiConfig {
  // CHANGE THIS LINE WHEN DEPLOYING TO PRODUCTION
  static const String API_BASE_URL = 'http://10.0.2.2:3000/api';
  static const String BASE_URL = API_BASE_URL;

  // Auth endpoints
  static const String LOGIN = '$API_BASE_URL/auth/login';
  static const String REGISTER = '$API_BASE_URL/auth/register';
  static const String LOGOUT = '$API_BASE_URL/auth/logout';

  // Profesionales endpoints
  static const String PROFESIONALES = '$API_BASE_URL/profesionales';
  static String profesionalById(int id) => '$API_BASE_URL/profesionales/$id';
  static const String PROFESIONALES_CREATE = '$API_BASE_URL/profesionales';
  static String profesionalesPendientes(String estado) =>
      '$API_BASE_URL/profesionales?estado=$estado';

  // Defensas endpoints
  static const String DEFENSAS = '$API_BASE_URL/defensas';
  static String defensaById(int id) => '$API_BASE_URL/defensas/$id';
  static const String DEFENSAS_CREATE = '$API_BASE_URL/defensas';
  static String defensaPostulantes(int defensaId) =>
      '$API_BASE_URL/defensas/$defensaId/postulantes';

  // Pagos endpoints
  static const String PAGOS = '$API_BASE_URL/pagos';
  static String pagoById(int id) => '$API_BASE_URL/pagos/$id';
  static const String PAGOS_CREATE = '$API_BASE_URL/pagos';
  static String pagoUploadComprobante(int pagoId) =>
      '$API_BASE_URL/pagos/$pagoId/upload';

  // Horarios endpoints
  static const String HORARIOS = '$API_BASE_URL/horarios';
}
