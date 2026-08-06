/// Tipos de fallo de autenticación tipados.
///
/// Permite mapear errores de datasources/red a mensajes y decisiones de UI sin
/// depender de excepciones genéricas.
enum AuthFailureType {
  /// Credenciales inválidas (email o contraseña incorrectos).
  invalidCredentials,

  /// El usuario está deshabilitado.
  userDisabled,

  /// El email no está verificado.
  emailNotVerified,

  /// La sesión expiró.
  sessionExpired,

  /// No hay sesión disponible para restaurar.
  sessionUnavailable,

  /// Configuración del servicio de autenticación ausente o inválida.
  configurationMissing,

  /// Error de red o servicio no alcanzable.
  networkUnavailable,

  /// Operación no autorizada.
  unauthorized,

  /// Fallo no clasificado.
  unknown,
}
