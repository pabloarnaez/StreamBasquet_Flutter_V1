/// Contrato base para las fuentes remotas de autenticación.
abstract class AuthRemoteDataSource {
  /// Obtiene el usuario autenticado actual.
  Future<dynamic> getCurrentUser();

  /// Realiza el inicio de sesión con credenciales.
  Future<dynamic> login({required String email, required String password});

  /// Cierra la sesión activa.
  Future<void> logout();
}
