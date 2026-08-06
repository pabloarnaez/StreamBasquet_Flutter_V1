/// Cliente remoto de autenticación abstraído.
///
/// Define el contrato del gateway remoto sin depender de ningún SDK
/// (p.ej. supabase_flutter). La implementación concreta se inyecta en el
/// datasource de autenticación de Supabase.
library;

import 'dart:async';

/// Sesión remota devuelta por el gateway.
class RemoteAuthSession {
  const RemoteAuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.expiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final String userId;
  final DateTime expiresAt;
}

/// Actualización de usuario enviada al gateway remoto.
class RemoteAuthUserUpdate {
  const RemoteAuthUserUpdate({this.displayName, this.avatarUrl});

  final String? displayName;
  final String? avatarUrl;
}

abstract interface class RemoteAuthClient {
  Future<RemoteAuthSession> signInWithPassword({
    required String email,
    required String password,
  });

  Future<RemoteAuthSession?> currentSession();

  Future<RemoteAuthSession?> restoreSession();

  Future<RemoteAuthSession> refreshSession();

  Future<void> signOut();

  Future<void> resetPasswordForEmail(String email);

  Future<void> updateUser(RemoteAuthUserUpdate update);

  Stream<RemoteAuthSession?> onAuthStateChange();
}
