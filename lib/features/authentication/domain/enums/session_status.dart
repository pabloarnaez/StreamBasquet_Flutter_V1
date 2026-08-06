/// Estado de una sesión de autenticación.
enum SessionStatus {
  /// Sesión vigente.
  active,

  /// Sesión expirada por tiempo o por inactividad.
  expired,

  /// Sesión revocada (cierre, cambio de contraseña, etc.).
  revoked,
}
