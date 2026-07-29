import '../../domain/repositories/auth_repository.dart';

/// Implementación base del repositorio de autenticación.
class AuthRepositoryImpl implements AuthRepository {
  /// Crea una implementación base del repositorio.
  const AuthRepositoryImpl();

  @override
  Future<dynamic> getCurrentUser() async => null;

  @override
  Future<dynamic> login({
    required String email,
    required String password,
  }) async => null;

  @override
  Future<void> logout() async {}
}
