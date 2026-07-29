import '../repositories/auth_repository.dart';

/// Caso de uso base para iniciar sesión.
class LoginUseCase {
  /// Crea un caso de uso de login.
  const LoginUseCase(this.repository);

  /// Repositorio de autenticación utilizado.
  final AuthRepository repository;

  /// Ejecuta el inicio de sesión con las credenciales provistas.
  Future<dynamic> call({
    required String email,
    required String password,
  }) async {
    return repository.login(email: email, password: password);
  }
}
