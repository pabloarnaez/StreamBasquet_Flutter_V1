import 'dart:async';

import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/enums/auth_failure_type.dart';
import '../../domain/exceptions/auth_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_data_source.dart';

/// Implementación del repositorio de autenticación sobre un [AuthDataSource].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._datasource);

  final AuthDataSource _datasource;

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _datasource.signIn(email: email, password: password);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthFailureType.unknown);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _datasource.signOut();
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthFailureType.unknown);
    }
  }

  @override
  Future<AuthUser?> currentUser() async {
    return _datasource.currentUser();
  }

  @override
  Future<AuthSession?> currentSession() async {
    return _datasource.currentSession();
  }

  @override
  Future<AuthSession?> restoreSession() async {
    try {
      return await _datasource.restoreSession();
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthFailureType.sessionUnavailable);
    }
  }

  @override
  Future<AuthSession> refreshSession() async {
    try {
      return await _datasource.refreshSession();
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthFailureType.sessionExpired);
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      await _datasource.requestPasswordReset(email);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthFailureType.unknown);
    }
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    try {
      return await _datasource.updateProfile(profile);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthFailureType.unknown);
    }
  }

  @override
  Stream<AuthSession?> watchAuthState() => _datasource.watchAuthState();
}
