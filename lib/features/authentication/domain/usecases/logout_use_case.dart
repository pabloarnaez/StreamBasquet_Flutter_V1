import '../repositories/auth_repository.dart';

/// Caso de uso base para cerrar sesión.
class LogoutUseCase {
  /// Crea un caso de uso para cerrar sesión.
  const LogoutUseCase(this.repository);

  /// Repositorio de autenticación utilizado.
  final AuthRepository repository;

  /// Ejecuta el cierre de sesión.
  Future<void> call() async {
    await repository.logout();
  }
}
