import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/enums/auth_failure_type.dart';
import '../../domain/enums/auth_status.dart';
import '../../domain/exceptions/auth_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_providers.dart';
import '../services/auth_access_auditor.dart';
import 'auth_state.dart';

/// Controlador de autenticación.
///
/// Orquesta el ciclo de vida de autenticación sobre [AuthRepository] y expone
/// un estado inmutable ([AuthState]) consumido por la UI y los guards del
/// router.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    return const AuthState(status: AuthStatus.unknown);
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);
  AuthAccessAuditor get _auditor => ref.read(authAccessAuditorProvider);

  Future<void> restoreSession() async {
    state = state.copyWith(status: AuthStatus.authenticating);
    try {
      final session = await _repository.restoreSession();
      final user = await _repository.currentUser();
      if (session == null || user == null) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }
      unawaited(_auditor.recordSessionRestored(userId: user.id));
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
        session: session,
      );
    } on AuthException catch (e) {
      if (e.isSessionExpired) {
        unawaited(_auditor.recordAccessDenied(userId: '', resource: 'session'));
      }
      state = AuthState(
        status:
            e.isSessionExpired ? AuthStatus.error : AuthStatus.unauthenticated,
        failureType: e.type,
      );
    } catch (_) {
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        failureType: AuthFailureType.sessionUnavailable,
      );
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    state = state.copyWith(
      status: AuthStatus.authenticating,
      clearFailure: true,
    );
    try {
      final session = await _repository.signIn(
        email: email,
        password: password,
      );
      final user = await _repository.currentUser();
      unawaited(
        _auditor.recordSignInSuccess(userId: user?.id ?? session.userId),
      );
      state = AuthState(
        status: AuthStatus.authenticated,
        user:
            user ??
            AuthUser(
              id: session.userId,
              email: email,
              createdAt: DateTime.now(),
            ),
        session: session,
      );
      return true;
    } on AuthException catch (e) {
      unawaited(_auditor.recordSignInFailed(reason: e.type.name));
      state = AuthState(status: AuthStatus.error, failureType: e.type);
      return false;
    } catch (_) {
      unawaited(
        _auditor.recordSignInFailed(reason: AuthFailureType.unknown.name),
      );
      state = const AuthState(
        status: AuthStatus.error,
        failureType: AuthFailureType.unknown,
      );
      return false;
    }
  }

  Future<void> signOut() async {
    final userId = state.user?.id ?? '';
    state = state.copyWith(status: AuthStatus.signingOut);
    try {
      await _repository.signOut();
    } on AuthException {
      // El cierre siempre deja al usuario desautenticado.
    }
    if (userId.isNotEmpty) {
      unawaited(_auditor.recordSignOut(userId: userId));
    }
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> refreshSession() async {
    if (state.status != AuthStatus.authenticated) return;
    state = state.copyWith(status: AuthStatus.refreshing);
    try {
      final session = await _repository.refreshSession();
      state = state.copyWith(
        status: AuthStatus.authenticated,
        session: session,
        clearFailure: true,
      );
    } on AuthException catch (e) {
      if (e.isSessionExpired) {
        state = const AuthState(
          status: AuthStatus.error,
          failureType: AuthFailureType.sessionExpired,
        );
        return;
      }
      state = state.copyWith(
        status: AuthStatus.authenticated,
        failureType: e.type,
      );
    } catch (_) {
      state = state.copyWith(status: AuthStatus.authenticated);
    }
  }

  Future<void> requestPasswordReset(String email) async {
    await _repository.requestPasswordReset(email);
  }

  Future<void> clearError() async {
    state = state.copyWith(clearFailure: true);
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
