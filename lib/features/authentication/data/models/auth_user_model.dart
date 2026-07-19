import '../../domain/entities/auth_user.dart';

/// Modelo base para representar un usuario autenticado.
class AuthUserModel extends AuthUser {
  /// Crea un modelo de usuario autenticado.
  const AuthUserModel({
    required super.id,
    super.email,
    super.displayName,
    super.photoUrl,
  });
}
