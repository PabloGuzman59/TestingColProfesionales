import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  /// Obtener token guardado
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_token');
  }

  /// Obtener ID de usuario
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  /// Obtener rol del usuario
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role');
  }

  /// Obtener email guardado
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }

  /// Verificar si el usuario está logueado
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final userId = await getUserId();
    return token != null && token.isNotEmpty && userId != null;
  }

  /// Guardar sesión
  static Future<void> saveSession({
    required String token,
    required int userId,
    required String role,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_token', token);
    await prefs.setInt('user_id', userId);
    await prefs.setString('user_role', role);
    await prefs.setString('user_email', email);
    print('[v0] Sesión guardada correctamente');
  }

  /// Cerrar sesión - limpia TODA la sesión para evitar que al reabrir la app aparezca logueado
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Usar clear() en lugar de remove() individual para asegurar que toda la sesión se limpie
    await prefs.clear();
    print('[v0] Sesión cerrada completamente');
  }

  /// Limpiar toda la data
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
