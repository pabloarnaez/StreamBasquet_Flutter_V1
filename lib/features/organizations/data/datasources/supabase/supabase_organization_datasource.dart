import '../../../domain/entities/organization.dart';
import '../../../domain/entities/organization_settings.dart';

/// Puerto remoto necesario para conectar organizaciones con Supabase.
///
/// La implementación concreta se inyecta desde infraestructura; dominio y
/// presentación nunca acceden al cliente Supabase directamente.
abstract interface class OrganizationRemoteGateway {
  Future<Map<String, dynamic>?> selectOrganizationById(String id);
  Future<Map<String, dynamic>?> selectOrganizationBySlug(String slug);
  Future<List<Map<String, dynamic>>> selectOrganizationsForUser(String userId);
  Future<Map<String, dynamic>> insertOrganization(Map<String, dynamic> values);
  Future<Map<String, dynamic>> updateOrganization(Map<String, dynamic> values);
  Future<Map<String, dynamic>?> selectSettings(String organizationId);
  Future<Map<String, dynamic>> upsertSettings(Map<String, dynamic> values);
}

/// Datasource Supabase preparado mediante un gateway testeable.
class SupabaseOrganizationDatasource {
  const SupabaseOrganizationDatasource(this.gateway);

  final OrganizationRemoteGateway gateway;

  Future<Organization?> getById(String id) async {
    final row = await gateway.selectOrganizationById(id);
    return row == null ? null : Organization.fromJson(row);
  }

  Future<Organization?> getBySlug(String slug) async {
    final row = await gateway.selectOrganizationBySlug(slug);
    return row == null ? null : Organization.fromJson(row);
  }

  Future<List<Organization>> getForUser(String userId) async {
    final rows = await gateway.selectOrganizationsForUser(userId);
    return rows.map(Organization.fromJson).toList(growable: false);
  }

  Future<Organization> create(Organization organization) async {
    return Organization.fromJson(
      await gateway.insertOrganization(organization.toJson()),
    );
  }

  Future<Organization> update(Organization organization) async {
    return Organization.fromJson(
      await gateway.updateOrganization(organization.toJson()),
    );
  }

  Future<OrganizationSettings?> getSettings(String organizationId) async {
    final row = await gateway.selectSettings(organizationId);
    return row == null ? null : OrganizationSettings.fromJson(row);
  }

  Future<OrganizationSettings> saveSettings(
    OrganizationSettings settings,
  ) async {
    return OrganizationSettings.fromJson(
      await gateway.upsertSettings(settings.toJson()),
    );
  }
}
