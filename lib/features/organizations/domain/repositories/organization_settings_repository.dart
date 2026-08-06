import '../entities/organization_settings.dart';

/// Contrato de acceso a la configuración de organizaciones.
abstract interface class OrganizationSettingsRepository {
  Future<OrganizationSettings?> getByOrganization(String organizationId);

  Future<OrganizationSettings> save(
    String organizationId,
    OrganizationSettings settings,
  );
}
