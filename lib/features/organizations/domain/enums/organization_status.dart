/// Estado del ciclo de vida de una organización.
enum OrganizationStatus {
  /// La organización fue creada y está activa.
  active,

  /// La organización está suspendida temporalmente.
  suspended,

  /// La organización fue archivada y ya no puede operar.
  archived,
}
