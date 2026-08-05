sealed class TenantException implements Exception {
  const TenantException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class InvalidOrganizationId extends TenantException {
  const InvalidOrganizationId() : super('organizationId no puede estar vacío.');
}

final class TenantContextRequired extends TenantException {
  const TenantContextRequired() : super('Se requiere un contexto de tenant.');
}

final class TenantMismatch extends TenantException {
  const TenantMismatch()
    : super('La entidad no pertenece al tenant solicitado.');
}

final class CrossTenantAccessDenied extends TenantException {
  const CrossTenantAccessDenied()
    : super('Acceso a un recurso de otro tenant denegado.');
}

final class ResourceNotFoundInTenant extends TenantException {
  const ResourceNotFoundInTenant(String resource, String id)
    : super('$resource "$id" no existe en el tenant solicitado.');
}

String requireOrganizationId(String organizationId) {
  if (organizationId.trim().isEmpty) throw const InvalidOrganizationId();
  return organizationId;
}

String organizationIdFromJson(Map<String, dynamic> json) {
  final value = json['organizationId'];
  if (value == null) throw const TenantContextRequired();
  return requireOrganizationId(value.toString());
}
