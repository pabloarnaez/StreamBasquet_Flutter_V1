import 'dart:async';

import '../../../domain/entities/auth_session.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/enums/auth_failure_type.dart';
import '../../../domain/enums/session_status.dart';
import '../../../domain/exceptions/auth_exception.dart';
import '../auth_data_source.dart';

/// Usuario semilla para el datasource en memoria (usado en tests y demos).
class MemorySeedUser {
  const MemorySeedUser({required this.user, required this.password});

  final AuthUser user;
  final String password;
}

/// Datasource de autenticación en memoria.
///
/// Totalmente testable: recibe un reloj inyectable, permite sembrar usuarios y
/// fallos programados, emite cambios de sesión por stream y devuelve copias
/// defensivas.
class MemoryAuthDatasource implements AuthDataSource {
  MemoryAuthDatasource({
    DateTime Function()? now,
    List<MemorySeedUser>? seedUsers,
  }) : _now = now ?? DateTime.now {
    for (final seed in seedUsers ?? const <MemorySeedUser>[]) {
      _users[seed.user.email.toLowerCase()] = seed;
    }
  }

  final DateTime Function() _now;
  final Map<String, MemorySeedUser> _users = {};
  final StreamController<AuthSession?> _authStateController =
      StreamController<AuthSession?>.broadcast();
  AuthSession? _currentSession;
  AuthUser? _currentUser;
  AuthFailureType? _nextFailure;

  DateTime get now => _now();

  /// Programa un fallo que se lanza en la próxima operación.
  void injectFailure(AuthFailureType type) {
    _nextFailure = type;
  }

  /// Limpia cualquier fallo programado.
  void clearFailures() {
    _nextFailure = null;
  }

  /// Siembra un usuario con su contraseña.
  void seedUser(MemorySeedUser seed) {
    _users[seed.user.email.toLowerCase()] = seed;
  }

  /// Expone el usuario actual (copia defensiva).
  AuthUser? get currentUserSnapshot => _currentUser;

  @override
  Stream<AuthSession?> watchAuthState() => _authStateController.stream;

  @override
  Future<AuthSession?> currentSession() async => _currentSession;

  @override
  Future<AuthUser?> currentUser() async => _currentUser;

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    _throwIfFailure();
    final seed = _users[email.trim().toLowerCase()];
    if (seed == null || seed.password != password) {
      throw const AuthException(AuthFailureType.invalidCredentials);
    }
    if (!seed.user.isEmailVerified) {
      throw const AuthException(AuthFailureType.emailNotVerified);
    }
    if (!seed.user.isActive) {
      throw const AuthException(AuthFailureType.userDisabled);
    }
    final session = _createSession(seed.user.id);
    _currentSession = session;
    _currentUser = seed.user;
    _emit(_currentSession);
    return session;
  }

  @override
  Future<void> signOut() async {
    _currentSession = null;
    _currentUser = null;
    _emit(null);
  }

  @override
  Future<AuthSession?> restoreSession() async {
    _throwIfFailure();
    final session = _currentSession;
    if (session == null) return null;
    if (session.status != SessionStatus.active || session.isExpiredAt(_now())) {
      _currentSession = null;
      _emit(null);
      throw const AuthException(AuthFailureType.sessionExpired);
    }
    return _copy(session);
  }

  @override
  Future<AuthSession> refreshSession() async {
    _throwIfFailure();
    final session = _currentSession;
    if (session == null) {
      throw const AuthException(AuthFailureType.sessionUnavailable);
    }
    final refreshed = _createSession(session.userId);
    _currentSession = refreshed;
    _emit(_currentSession);
    return refreshed;
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    _throwIfFailure();
    final seed = _users[email.trim().toLowerCase()];
    if (seed == null) {
      throw const AuthException(AuthFailureType.invalidCredentials);
    }
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    _throwIfFailure();
    final current = _currentUser;
    if (current == null) {
      throw const AuthException(AuthFailureType.sessionUnavailable);
    }
    _currentUser = current.copyWith(
      displayName: profile.displayName,
      avatarUrl: profile.avatarUrl,
    );
    return profile;
  }

  AuthSession _createSession(String userId) {
    return AuthSession(
      id: 'session-$userId',
      userId: userId,
      accessToken: 'access-token-$userId-${now.millisecondsSinceEpoch}',
      refreshToken: 'refresh-token-$userId',
      status: SessionStatus.active,
      expiresAt: now.add(const Duration(hours: 1)),
      createdAt: now,
    );
  }

  void _emit(AuthSession? session) {
    _authStateController.add(session);
  }

  void _throwIfFailure() {
    final failure = _nextFailure;
    if (failure != null) {
      _nextFailure = null;
      throw AuthException(failure);
    }
  }

  AuthSession _copy(AuthSession session) => AuthSession(
    id: session.id,
    userId: session.userId,
    accessToken: session.accessToken,
    refreshToken: session.refreshToken,
    status: session.status,
    expiresAt: session.expiresAt,
    createdAt: session.createdAt,
  );
}
