/// Entidad base para representar un usuario autenticado.
class AuthUser {
  /// Crea una entidad de usuario autenticado.
  const AuthUser({
    required this.id,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  /// Identificador único del usuario.
  final String id;

  /// Correo electrónico del usuario.
  final String? email;

  /// Nombre mostrado del usuario.
  final String? displayName;

  /// URL de la foto del usuario.
  final String? photoUrl;
}
