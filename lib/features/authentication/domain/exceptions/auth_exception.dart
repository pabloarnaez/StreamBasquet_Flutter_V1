import '../enums/auth_failure_type.dart';

/// Excepción tipada del dominio de autenticación.
class AuthException implements Exception {
  const AuthException(this.type, [this.message]);

  /// Tipo de fallo, útil para decisiones de UI sin parsear strings.
  final AuthFailureType type;

  /// Mensaje legible opcional.
  final String? message;

  bool get isInvalidCredentials => type == AuthFailureType.invalidCredentials;
  bool get isSessionExpired => type == AuthFailureType.sessionExpired;
  bool get isConfigurationMissing =>
      type == AuthFailureType.configurationMissing;

  @override
  String toString() =>
      'AuthException(${type.name}${message == null ? '' : ': $message'})';
}
