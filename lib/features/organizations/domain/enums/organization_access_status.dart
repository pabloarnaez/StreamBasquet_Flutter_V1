/// Estado de acceso del usuario autenticado respecto del contexto multi-tenant.
enum OrganizationAccessStatus {
  /// Cargando el contexto de organizaciones.
  loading,

  /// El usuario no pertenece a ninguna organización.
  noOrganizations,

  /// El usuario tiene organizaciones pero aún no seleccionó una.
  selectionRequired,

  /// Hay una organización activa y el acceso está habilitado.
  active,

  /// El acceso a la organización activa fue denegado.
  accessDenied,

  /// La organización activa está archivada y ya no puede operar.
  organizationArchived,

  /// Ocurrió un error al resolver el contexto.
  error,
}
