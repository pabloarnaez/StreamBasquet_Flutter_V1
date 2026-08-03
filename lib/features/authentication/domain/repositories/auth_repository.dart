import '../entities/auth_session.dart';
import '../entities/auth_user.dart';
import '../entities/user_profile.dart';

/// Contrato de repositorio de autenticación.
///
/// Declara operaciones de autenticación con errores tipados ([AuthException]).
/// La implementación concreta decide si usa un datasource remoto (Supabase) o
/// uno local en memoria.
abstract interface class AuthRepository {
  /// Inicia sesión con credenciales.
  Future<AuthSession> signIn({required String email, required String password});

  /// Cierra la sesión actual.
  Future<void> signOut();

  /// Devuelve el usuario autenticado, o `null` si no hay sesión.
  Future<AuthUser?> currentUser();

  /// Devuelve la sesión vigente, o `null` si no hay sesión.
  Future<AuthSession?> currentSession();

  /// Restaura la sesión persistida (por ejemplo al abrir la app).
  Future<AuthSession?> restoreSession();

  /// Renueva la sesión actual.
  Future<AuthSession> refreshSession();

  /// Solicita restablecimiento de contraseña para [email].
  Future<void> requestPasswordReset(String email);

  /// Actualiza el perfil del usuario autenticado.
  Future<UserProfile> updateProfile(UserProfile profile);

  /// Emite la sesión vigente cada vez que cambia el estado de autenticación.
  Stream<AuthSession?> watchAuthState();
}
