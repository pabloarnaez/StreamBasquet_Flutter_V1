/// Estado de la membresía de un usuario en una organización.
enum MembershipStatus {
  /// Invitado, aún no aceptó.
  invited,

  /// Activo.
  active,

  /// Deshabilitado temporalmente.
  disabled,

  /// Eliminado/revocado.
  removed,
}
