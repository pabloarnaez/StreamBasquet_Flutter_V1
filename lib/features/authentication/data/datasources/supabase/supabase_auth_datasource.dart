import 'dart:async';

import '../../../domain/entities/auth_session.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/enums/auth_failure_type.dart';
import '../../../domain/enums/session_status.dart';
import '../../../domain/exceptions/auth_exception.dart';
import '../auth_data_source.dart';
import 'remote_auth_client.dart';

/// Datasource de autenticación sobre Supabase.
///
/// Adapta [RemoteAuthClient] al contrato [AuthDataSource] sin depender del SDK
/// de Supabase. Cuando el cliente no está disponible o falla, traduce los
/// errores a [AuthException] tipada.
class SupabaseAuthDatasource implements AuthDataSource {
  SupabaseAuthDatasource({
    required RemoteAuthClient client,
    DateTime Function()? now,
  }) : _client = client,
       _now = now ?? DateTime.now;

  final RemoteAuthClient _client;
  final DateTime Function() _now;

  AuthUser? _currentUser;
  AuthSession? _currentSession;
  StreamController<AuthSession?>? _authStateController;

  @override
  Stream<AuthSession?> watchAuthState() {
    return _authStateController?.stream ?? const Stream.empty();
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final remote = await _client.signInWithPassword(
        email: email,
        password: password,
      );
      return _toSession(remote);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthFailureType.unknown);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.signOut();
      _currentSession = null;
      _currentUser = null;
      _authStateController?.add(null);
    } catch (_) {
      throw const AuthException(AuthFailureType.unknown);
    }
  }

  @override
  Future<AuthUser?> currentUser() async => _currentUser;

  @override
  Future<AuthSession?> currentSession() async => _currentSession;

  @override
  Future<AuthSession?> restoreSession() async {
    try {
      final remote = await _client.restoreSession();
      if (remote == null) return null;
      final session = _toSession(remote);
      _currentSession = session;
      return session;
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthFailureType.sessionUnavailable);
    }
  }

  @override
  Future<AuthSession> refreshSession() async {
    try {
      final remote = await _client.refreshSession();
      return _toSession(remote);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthFailureType.sessionExpired);
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      await _client.resetPasswordForEmail(email);
    } catch (_) {
      throw const AuthException(AuthFailureType.unknown);
    }
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    try {
      await _client.updateUser(
        RemoteAuthUserUpdate(
          displayName: profile.displayName,
          avatarUrl: profile.avatarUrl,
        ),
      );
      return profile;
    } catch (_) {
      throw const AuthException(AuthFailureType.unknown);
    }
  }

  AuthSession _toSession(RemoteAuthSession remote) {
    final session = AuthSession(
      id: 'remote-session-${remote.userId}',
      userId: remote.userId,
      accessToken: remote.accessToken,
      refreshToken: remote.refreshToken,
      status: SessionStatus.active,
      expiresAt: remote.expiresAt,
      createdAt: _now(),
    );
    _currentSession = session;
    _currentUser ??= AuthUser(
      id: remote.user.id,
      email: remote.user.email,
      displayName: remote.user.displayName,
      avatarUrl: remote.user.avatarUrl,
      isEmailVerified: remote.user.isEmailVerified,
      isActive: remote.user.isActive,
      createdAt: remote.user.createdAt,
    );
    _authStateController ??= StreamController<AuthSession?>.broadcast();
    _authStateController?.add(session);
    return session;
  }
}
