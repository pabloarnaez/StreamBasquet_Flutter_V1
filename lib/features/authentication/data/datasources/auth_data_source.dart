import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/user_profile.dart';

/// Contrato de datasource de autenticación.
///
/// Operaciones de bajo nivel sobre la fuente de autenticación. Las
/// implementaciones pueden ser locales (memoria) o remotas (Supabase).
abstract interface class AuthDataSource {
  Future<AuthSession> signIn({required String email, required String password});

  Future<void> signOut();

  Future<AuthUser?> currentUser();

  Future<AuthSession?> currentSession();

  Future<AuthSession?> restoreSession();

  Future<AuthSession> refreshSession();

  Future<void> requestPasswordReset(String email);

  Future<UserProfile> updateProfile(UserProfile profile);

  Stream<AuthSession?> watchAuthState();
}
