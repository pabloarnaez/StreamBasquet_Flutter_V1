import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../domain/enums/auth_failure_type.dart';
import '../../../domain/exceptions/auth_exception.dart' as domain;
import 'remote_auth_client.dart';

/// Cliente de autenticaciÃ³n real sobre Supabase.
///
/// Implementa [RemoteAuthClient] apoyÃ¡ndose en el SDK. Traduce los errores de
/// GoTrue a [AuthFailureType] tipados y expone un mapeador puro
/// ([SupabaseAuthErrorMapper]) testeable sin conexiÃ³n.
class SupabaseAuthClient implements RemoteAuthClient {
  SupabaseAuthClient(this._client);

  final SupabaseClient _client;

  @override
  Future<RemoteAuthSession> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final session = response.session;
      final user = response.user;
      if (session == null || user == null) {
        throw const domain.AuthException(AuthFailureType.invalidCredentials);
      }
      return _toSession(session, user);
    } on AuthException catch (error) {
      if (error.code == 'email_not_confirmed') {
        throw const domain.AuthException(AuthFailureType.emailNotVerified);
      }
      throw const domain.AuthException(AuthFailureType.invalidCredentials);
    } on domain.AuthException {
      rethrow;
    } catch (error) {
      throw domain.AuthException(SupabaseAuthErrorMapper.from(error));
    }
  }

  @override
  Future<RemoteAuthSession?> currentSession() async {
    final session = _client.auth.currentSession;
    if (session == null) return null;
    return _toSession(session, session.user);
  }

  @override
  Future<RemoteAuthSession?> restoreSession() async {
    final session = _client.auth.currentSession;
    if (session == null) return null;
    return _toSession(session, session.user);
  }

  @override
  Future<RemoteAuthSession> refreshSession() async {
    try {
      final response = await _client.auth.refreshSession();
      final session = response.session;
      final user = response.user;
      if (session == null || user == null) {
        throw const domain.AuthException(AuthFailureType.sessionExpired);
      }
      return _toSession(session, user);
    } on domain.AuthException {
      rethrow;
    } catch (error) {
      throw domain.AuthException(SupabaseAuthErrorMapper.from(error));
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  Future<void> resetPasswordForEmail(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  @override
  Future<void> updateUser(RemoteAuthUserUpdate update) async {
    await _client.auth.updateUser(
      UserAttributes(
        data: {
          if (update.displayName != null) 'display_name': update.displayName,
          if (update.avatarUrl != null) 'avatar_url': update.avatarUrl,
        },
      ),
    );
  }

  @override
  Stream<RemoteAuthSession?> onAuthStateChange() {
    return _client.auth.onAuthStateChange.map((event) {
      final session = event.session;
      final user = session?.user;
      if (session == null || user == null) return null;
      return _toSession(session, user);
    });
  }

  RemoteAuthSession _toSession(Session session, User user) {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    return RemoteAuthSession(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken ?? '',
      expiresAt:
          session.expiresAt != null
              ? DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000)
              : DateTime.fromMillisecondsSinceEpoch(0),
      user: RemoteAuthUserInfo(
        id: user.id,
        email: user.email ?? '',
        displayName:
            metadata['display_name']?.toString() ??
            metadata['name']?.toString(),
        avatarUrl: metadata['avatar_url']?.toString(),
        isEmailVerified: user.emailConfirmedAt != null,
        isActive: !user.isAnonymous,
        createdAt:
            DateTime.tryParse(user.createdAt) ??
            DateTime.fromMillisecondsSinceEpoch(0),
      ),
    );
  }
}

/// Mapea errores de GoTrue/red a [AuthFailureType] del dominio.
class SupabaseAuthErrorMapper {
  const SupabaseAuthErrorMapper._();

  static AuthFailureType from(Object error) {
    if (error is AuthException) {
      switch (error.code) {
        case 'invalid_credentials':
        case 'user_not_found':
          return AuthFailureType.invalidCredentials;
        case 'email_not_confirmed':
          return AuthFailureType.emailNotVerified;
        case 'user_disabled':
          return AuthFailureType.userDisabled;
        case 'session_expired':
        case 'refresh_token_not_found':
        case 'refresh_token_revoked':
        case 'refresh_token_used':
        case 'new_session_expired':
        case 'bad_json':
          return AuthFailureType.sessionExpired;
        default:
          return AuthFailureType.unknown;
      }
    }
    return AuthFailureType.networkUnavailable;
  }
}
