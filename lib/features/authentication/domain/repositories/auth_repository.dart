/// Contrato base del repositorio de autenticación.
abstract class AuthRepository {
  /// Obtiene el usuario autenticado actual.
  Future<dynamic> getCurrentUser();

  /// Inicia sesión con credenciales.
  Future<dynamic> login({required String email, required String password});

  /// Cierra la sesión activa.
  Future<void> logout();
}
