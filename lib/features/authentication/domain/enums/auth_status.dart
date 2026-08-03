/// Estados del ciclo de vida de autenticación del usuario.
///
/// Es la fuente de verdad para el controlador de autenticación y los guards
/// del router.
enum AuthStatus {
  /// No se conoce todavía el estado (sesión no restaurada).
  unknown,

  /// Usuario no autenticado.
  unauthenticated,

  /// Se está autenticando (login en curso).
  authenticating,

  /// Usuario autenticado y con sesión válida.
  authenticated,

  /// Sesión en proceso de renovación.
  refreshing,

  /// Se está cerrando la sesión.
  signingOut,

  /// Fallo de autenticación (ver [AuthFailureType]).
  error,
}
